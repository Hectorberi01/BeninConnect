using BeninConnect.Modules.Jobs.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Jobs.Application.Abstractions;
using BeninConnect.Modules.Jobs.Domain.Enums;
using BeninConnect.Modules.Jobs.Domain.Offer;

namespace BeninConnect.Modules.Jobs.Application.Importer;

/// <summary>Doublons entre sources : liaison à l'import, libération quand l'offre principale expire.</summary>
public sealed class JobDuplicates(IJobsDb db)
{
    /// <summary>Même empreinte qu'une offre active d'une autre source : la moins prioritaire devient doublon.</summary>
    public async Task<int> LinkAsync(JobSource source, List<JobOffer> created, CancellationToken ct)
    {
        var candidates = created.Where(o => o.Status == JobOfferStatus.Active).ToList();
        if (candidates.Count == 0)
        {
            return 0;
        }

        var prints = candidates.Select(o => o.Fingerprint).Distinct().ToList();
        var others = await db.Offers
            .Where(o => o.Source != source && o.Status == JobOfferStatus.Active && o.DuplicateOfId == null && prints.Contains(o.Fingerprint))
            .ToListAsync(ct);
        var duplicates = 0;
        foreach (var offer in candidates)
        {
            var other = others.Where(o => o.Fingerprint == offer.Fingerprint).OrderBy(o => o.Source).FirstOrDefault();
            if (other is null)
            {
                continue;
            }

            duplicates++;
            if (other.Source < source)
            {
                offer.MarkDuplicateOf(other.Id);
            }
            else
            {
                foreach (var weaker in others.Where(o => o.Fingerprint == offer.Fingerprint))
                {
                    weaker.MarkDuplicateOf(offer.Id);
                }
            }
        }

        return duplicates;
    }

    /// <summary>Les doublons d'une offre expirée redeviennent visibles.</summary>
    public async Task ReleaseAsync(IReadOnlyCollection<Guid> expired, CancellationToken ct)
    {
        if (expired.Count == 0)
        {
            return;
        }

        foreach (var duplicate in await db.Offers.Where(o => o.DuplicateOfId != null && expired.Contains(o.DuplicateOfId.Value)).ToListAsync(ct))
        {
            duplicate.MarkDuplicateOf(null);
        }

        await db.SaveChangesAsync(ct);
    }
}
