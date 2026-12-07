using BeninConnect.Modules.Jobs.Domain;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using BeninConnect.Modules.Jobs.Application.Abstractions;
using BeninConnect.Modules.Jobs.Application.Dtos;
using BeninConnect.Modules.Jobs.Domain.Enums;

namespace BeninConnect.Modules.Jobs.Application.Importer;

/// <summary>Import d'une source : lecture des recherches page par page, expiration et purge, compte rendu.</summary>
public sealed class JobImporter(
    IJobsDb db, IEnumerable<IJobOfferSource> adapters, JobSourceConfigs sourceConfigs, JobOfferPages pages, JobExpiry expiry, TimeProvider clock,
    ILogger<JobImporter> log)
{
    private const int PageSize = 150;

    public async Task<ImportReport> RunAsync(JobSource source, CancellationToken ct)
    {
        await sourceConfigs.EnsureConfigAsync(ct);
        var config = await db.Sources.FirstAsync(s => s.Source == source, ct);
        var adapter = adapters.FirstOrDefault(a => a.Source == source)
                      ?? throw new InvalidOperationException($"Aucun adaptateur pour {source}.");
        var context = sourceConfigs.ContextFor(config);
        if (JobSourceConfig.NeedsSecret(source) && context.Secret is null)
        {
            config.Failed("Secret manquant ou illisible : saisissez-le dans la console.");
            config.Started(clock.GetUtcNow());
            await db.SaveChangesAsync(ct);
            return new ImportReport(source, 0, 0, 0, 0, 0, 0, [config.LastError!]);
        }

        config.Started(clock.GetUtcNow());
        await db.SaveChangesAsync(ct);

        var since = sourceConfigs.SinceDays(config);
        var searches = config.Searches.ToList();
        var settings = await db.Settings.AsNoTracking().FirstAsync(ct);
        var totals = new ImportCounters();
        var errors = new List<string>();

        foreach (var search in searches)
        {
            var counters = new ImportCounters();
            try
            {
                var page = new List<ImportedOfferData>(PageSize);
                await foreach (var item in adapter.FetchRecentAsync(context, search, since, ct))
                {
                    page.Add(item);
                    if (page.Count == PageSize)
                    {
                        await pages.SaveAsync(source, search.Key, page, settings.AlertKeywords, counters, ct);
                        page.Clear();
                    }
                }

                if (page.Count > 0)
                {
                    await pages.SaveAsync(source, search.Key, page, settings.AlertKeywords, counters, ct);
                }
            }
            catch (Exception ex) when (ex is not OperationCanceledException || !ct.IsCancellationRequested)
            {
                errors.Add($"{search.Key} : {ex.Message}");
                log.LogWarning(ex, "Emploi : recherche {Source}/{Search} en échec", source, search.Key);
            }

            log.LogInformation(
                "Emploi : {Source}/{Search} lues {Fetched}, ajoutées {Added}, mises à jour {Updated}, doublons {Duplicates}, masquées {Hidden}",
                source, search.Key, counters.Fetched, counters.Added, counters.Updated, counters.Duplicates, counters.Hidden);
            totals.Add(counters);
        }

        var expired = await expiry.ExpireAsync(source, adapter, context, ct);
        var purged = await expiry.PurgeAsync(ct);
        log.LogInformation("Emploi : {Source} expirées {Expired}, purgées {Purged}", source, expired, purged);

        db.ClearTracking();
        config = await db.Sources.FirstAsync(s => s.Source == source, ct);
        var allFailed = searches.Count > 0 && errors.Count == searches.Count;
        if (allFailed)
        {
            config.Failed(string.Join(" | ", errors));
        }
        else
        {
            config.Completed(totals.Added, totals.Updated, totals.Duplicates, totals.Hidden, expired,
                errors.Count > 0 ? string.Join(" | ", errors) : null, clock.GetUtcNow());
        }

        await db.SaveChangesAsync(ct);
        return new ImportReport(source, totals.Fetched, totals.Added, totals.Updated, totals.Duplicates, totals.Hidden, expired, errors);
    }
}
