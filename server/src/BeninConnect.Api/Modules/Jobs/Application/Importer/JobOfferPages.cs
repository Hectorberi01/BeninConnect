using BeninConnect.Modules.Jobs.Domain;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using BeninConnect.Modules.Jobs.Application.Abstractions;
using BeninConnect.Modules.Jobs.Domain.Enums;
using BeninConnect.Modules.Jobs.Domain.Offer;

namespace BeninConnect.Modules.Jobs.Application.Importer;

/// <summary>Enregistrement d'une page d'offres : mise à jour ou création, mots-clés d'alerte, doublons.</summary>
public sealed class JobOfferPages(IJobsDb db, JobDuplicates duplicates, TimeProvider clock, ILogger<JobOfferPages> log)
{
    public async Task SaveAsync(JobSource source, string searchKey, List<ImportedOfferData> page, IReadOnlyList<string> alerts,
        ImportCounters counters, CancellationToken ct)
    {
        var now = clock.GetUtcNow();
        var items = page.Where(i => !string.IsNullOrWhiteSpace(i.ExternalId)).DistinctBy(i => i.ExternalId).ToList();
        counters.Fetched += items.Count;
        var ids = items.Select(i => JobText.Cut(i.ExternalId, 200)).ToList();
        var existing = await db.Offers.Where(o => o.Source == source && ids.Contains(o.ExternalId)).ToDictionaryAsync(o => o.ExternalId, ct);

        var created = new List<JobOffer>();
        foreach (var item in items)
        {
            try
            {
                if (existing.TryGetValue(JobText.Cut(item.ExternalId, 200), out var offer))
                {
                    offer.Refresh(item, searchKey, now);
                    counters.Updated++;
                    continue;
                }

                offer = JobOffer.Import(source, item, searchKey, now);
                if (JobText.FindAlert(alerts, offer.Title, offer.Description, offer.CompanyName) is { } keyword)
                {
                    offer.FlagAlert(keyword);
                    counters.Hidden++;
                }

                db.Offers.Add(offer);
                created.Add(offer);
                counters.Added++;
            }
            catch (Exception ex) when (ex is BeninConnect.Shared.Domain.DomainErrors.DomainException)
            {
                log.LogDebug("Emploi : offre {Source}/{Id} ignorée ({Reason})", source, item.ExternalId, ex.Message);
            }
        }

        counters.Duplicates += await duplicates.LinkAsync(source, created, ct);
        await db.SaveChangesAsync(ct);
        db.ClearTracking();
    }
}
