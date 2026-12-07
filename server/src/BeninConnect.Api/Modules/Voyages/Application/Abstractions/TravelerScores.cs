using BeninConnect.Modules.Voyages.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Voyages.Application.Dtos;
using BeninConnect.Modules.Voyages.Domain.Enums;

namespace BeninConnect.Modules.Voyages.Application.Abstractions;

/// <summary>Note moyenne et badge des voyageurs, calculés à partir des avis et des livraisons.</summary>
public sealed class TravelerScores(IVoyagesDb db)
{
    /// <summary>Note moyenne reçue comme voyageur et badge « Voyageur de confiance ».</summary>
    public async Task<IReadOnlyDictionary<Guid, TravelerScore>> ScoresAsync(IEnumerable<Guid> travelerIds, CancellationToken ct)
    {
        var ids = travelerIds.Distinct().ToList();
        var reviews = await db.Reviews.AsNoTracking().Where(r => ids.Contains(r.TargetId) && r.AboutTraveler && !r.IsHidden)
            .Select(r => new { r.TargetId, r.Rating }).ToListAsync(ct);
        var deliveries = await db.Bookings.AsNoTracking().Where(b => ids.Contains(b.TravelerId) && b.Status == BookingStatus.Delivered)
            .GroupBy(b => b.TravelerId).Select(g => new { g.Key, Count = g.Count() }).ToDictionaryAsync(x => x.Key, x => x.Count, ct);
        return ids.ToDictionary(id => id, id =>
        {
            var mine = reviews.Where(r => r.TargetId == id).Select(r => r.Rating).ToList();
            var trusted = mine.Count(r => r >= VoyageRules.TrustedMinRating) >= VoyageRules.TrustedDeliveries;
            return new TravelerScore(mine.Count == 0 ? 0 : Math.Round(mine.Average(), 1), mine.Count, deliveries.GetValueOrDefault(id), trusted);
        });
    }
}
