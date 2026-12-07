using BeninConnect.Modules.Jobs.Domain;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using BeninConnect.Modules.Jobs.Application.Abstractions;
using BeninConnect.Modules.Jobs.Application.Dtos;
using BeninConnect.Modules.Jobs.Domain.Enums;

namespace BeninConnect.Modules.Jobs.Application.Importer;

/// <summary>Fin de vie des offres : expiration (date passée ou disparue de la source) et purge.</summary>
public sealed class JobExpiry(IJobsDb db, JobDuplicates duplicates, JobsOptions options, TimeProvider clock, ILogger<JobExpiry> log)
{
    /// <summary>Date de clôture passée, ou offre non revue vérifiée chez la source (nombre limité par passage).</summary>
    public async Task<int> ExpireAsync(JobSource source, IJobOfferSource adapter, JobSourceContext context, CancellationToken ct)
    {
        var now = clock.GetUtcNow();
        var expired = new List<Guid>();
        foreach (var offer in await db.Offers.Where(o => o.Source == source && o.Status == JobOfferStatus.Active && o.ClosingAt != null && o.ClosingAt <= now).ToListAsync(ct))
        {
            if (offer.Expire(now))
            {
                expired.Add(offer.Id);
            }
        }

        var stale = await db.Offers
            .Where(o => o.Source == source && o.Status == JobOfferStatus.Active && o.LastSeenAt < now.AddDays(-options.RecheckAfterDays))
            .OrderBy(o => o.LastSeenAt).Take(options.RechecksPerRun).ToListAsync(ct);
        foreach (var offer in stale)
        {
            bool? exists;
            try
            {
                exists = await adapter.StillExistsAsync(context, offer.ExternalId, ct);
            }
            catch (Exception ex) when (ex is not OperationCanceledException)
            {
                log.LogDebug(ex, "Emploi : vérification {Source}/{Id} impossible", source, offer.ExternalId);
                continue;
            }

            var gone = exists == false || (exists is null && offer.LastSeenAt < now.AddDays(-options.UnverifiableExpireAfterDays));
            if (gone && offer.Expire(now))
            {
                expired.Add(offer.Id);
            }
            else if (exists == true)
            {
                offer.Touch(now);
            }
        }

        await db.SaveChangesAsync(ct);
        await duplicates.ReleaseAsync(expired, ct);

        return expired.Count;
    }

    /// <summary>Offres expirées depuis longtemps : supprimées avec favoris et signalements.</summary>
    public async Task<int> PurgeAsync(CancellationToken ct)
    {
        var limit = clock.GetUtcNow().AddDays(-options.PurgeAfterDays);
        return await db.Offers.Where(o => o.Status == JobOfferStatus.Expired && o.ExpiredAt != null && o.ExpiredAt < limit).ExecuteDeleteAsync(ct);
    }
}
