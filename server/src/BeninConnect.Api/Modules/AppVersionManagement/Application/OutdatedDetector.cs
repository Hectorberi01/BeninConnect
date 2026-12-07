using BeninConnect.Modules.AppVersionManagement.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.AppVersionManagement.Application.Abstractions;
using BeninConnect.Modules.AppVersionManagement.Domain.UpdateCampaigns;

namespace BeninConnect.Modules.AppVersionManagement.Application;

/// <summary>
/// Détection quotidienne : membres dont l'installation la plus récente (par plateforme) n'est pas à jour.
/// Prépare une relance en attente de validation (la précédente non validée est remplacée) ; rien n'est envoyé ici.
/// </summary>
public sealed class OutdatedDetector(IAppVersionsDb db, AppVersionSettings settings, TimeProvider clock, ReleaseCatalog releaseCatalog)
{
    public async Task<(UpdateCampaign? Campaign, int Forgotten)> RunAsync(CancellationToken ct)
    {
        var now = clock.GetUtcNow();
        var forgotten = await db.Installations.Where(i => i.LastSeenAt < now.AddDays(-Math.Max(30, settings.ForgetAfterDays))).ExecuteDeleteAsync(ct);

        var releases = await releaseCatalog.GetAsync(ct);
        var rows = await db.Installations.AsNoTracking()
            .Where(i => i.AppCode == settings.AppCode && i.UserId != null && i.LastSeenAt >= now.AddDays(-settings.ActiveDays))
            .Select(i => new { UserId = i.UserId!.Value, i.Platform, i.Version, i.LastSeenAt })
            .ToListAsync(ct);

        // Relancés récemment, ou dans une relance en cours d'envoi
        var recent = now.AddDays(-Math.Max(1, settings.NotifyEveryDays));
        var excluded = (await db.Recipients.AsNoTracking()
            .Where(r => (r.Status == RecipientStatus.Sent && r.NotifiedAt >= recent)
                        || (r.Status == RecipientStatus.Pending && db.Campaigns.Any(c => c.Id == r.CampaignId && c.Status == CampaignStatus.Approved)))
            .Select(r => r.UserId).ToListAsync(ct)).ToHashSet();

        var recipients = AppVersionsData.LatestPerUserAndPlatform(rows, r => r.UserId, r => r.Platform, r => r.LastSeenAt)
            .Select(r => (Row: r, Release: releases.GetValueOrDefault(r.Platform)))
            .Where(x => x.Release is not null && !excluded.Contains(x.Row.UserId))
            .Select(x => (x.Row, x.Release, Status: x.Release!.StatusOf(x.Row.Version)))
            .Where(x => x.Status.IsOutdated() && x.Release!.Target is not null)
            // Un membre, une relance : la plus urgente de ses plateformes
            .GroupBy(x => x.Row.UserId)
            .Select(g => g.OrderByDescending(x => x.Status).First())
            .Select(x => CampaignRecipient.For(x.Row.UserId, x.Row.Platform, x.Row.Version, x.Release!.Target!, x.Status == UpdateStatus.UpdateRequired))
            .ToList();

        foreach (var pending in await db.Campaigns.Where(c => c.AppCode == settings.AppCode && c.Status == CampaignStatus.PendingApproval).ToListAsync(ct))
        {
            pending.Supersede();
        }

        UpdateCampaign? campaign = null;
        if (recipients.Count > 0)
        {
            campaign = UpdateCampaign.Prepare(settings.AppCode, recipients, now);
            db.Campaigns.Add(campaign);
        }

        await db.SaveChangesAsync(ct);
        return (campaign, forgotten);
    }
}
