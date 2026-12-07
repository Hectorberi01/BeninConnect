using BeninConnect.Modules.Jobs.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Jobs.Application.Abstractions;
using BeninConnect.Modules.Jobs.Application.Dtos;
using BeninConnect.Modules.Jobs.Application.Importer;
using BeninConnect.Modules.Jobs.Domain.Enums;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Dtos;

namespace BeninConnect.Modules.Jobs.Application.AdminJobs;

/// <summary>Vue d'ensemble de la console : sources, réglages, compteurs d'offres.</summary>
public sealed class JobsAdminOverview(IJobsDb db, JobSourceConfigs sourceConfigs, JobsOptions options, AdminJobSourceViews sourceViews)
{
    public async Task<JobsAdminOverviewDto> ReadAsync(CancellationToken ct)
    {
        await sourceConfigs.EnsureConfigAsync(ct);
        // Ordre de priorité des sources (la colonne est du texte : tri en mémoire)
        var sources = (await db.Sources.AsNoTracking().ToListAsync(ct)).OrderBy(s => s.Source).ToList();
        var active = await sourceViews.ActiveCountsAsync(ct);
        var settings = await db.Settings.AsNoTracking().FirstAsync(ct);
        var counts = new List<LabelCount>
        {
            new("Actives", await db.Offers.CountAsync(o => o.Status == JobOfferStatus.Active && o.DuplicateOfId == null, ct)),
            new("À revoir", await db.Offers.CountAsync(o => o.NeedsReview, ct)),
            new("Masquées", await db.Offers.CountAsync(o => o.Status == JobOfferStatus.Hidden, ct)),
            new("Doublons", await db.Offers.CountAsync(o => o.Status == JobOfferStatus.Active && o.DuplicateOfId != null, ct)),
            new("Expirées", await db.Offers.CountAsync(o => o.Status == JobOfferStatus.Expired, ct))
        };
        return new JobsAdminOverviewDto(options.WorkerEnabled, sources.Select(s => sourceViews.ToDto(s, active)).ToList(), settings.AlertKeywords,
            settings.ReportThreshold, counts);
    }
}
