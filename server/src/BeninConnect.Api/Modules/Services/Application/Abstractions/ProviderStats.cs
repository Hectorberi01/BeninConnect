using BeninConnect.Modules.Services.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Services.Domain.Enums;

namespace BeninConnect.Modules.Services.Application.Abstractions;

/// <summary>Statistiques recalculées d'un prestataire : note, taux et délai de réponse.</summary>
public sealed class ProviderStats(IServicesDb db)
{
    /// <summary>Taux de réponse et délai médian, recalculés à chaque réponse du prestataire.</summary>
    public async Task RefreshResponseStatsAsync(ProviderProfile provider, CancellationToken ct)
    {
        var requests = await db.Requests.AsNoTracking().Where(r => r.ProviderId == provider.Id)
            .Where(r => r.RespondedAt != null || r.Status != RequestStatus.Cancelled)
            .Select(r => new { r.CreatedAt, r.RespondedAt }).ToListAsync(ct);
        var minutes = requests.Where(r => r.RespondedAt != null).Select(r => (int)(r.RespondedAt!.Value - r.CreatedAt).TotalMinutes).Order().ToList();
        var median = minutes.Count == 0 ? (int?)null : minutes[minutes.Count / 2];
        provider.SetResponseStats(requests.Count == 0 ? 0 : (double)minutes.Count / requests.Count, median);
    }

    /// <summary>Moyenne et nombre d'avis publiés.</summary>
    public async Task RefreshRatingAsync(Guid providerId, CancellationToken ct)
    {
        var provider = await db.Providers.FirstOrDefaultAsync(p => p.Id == providerId, ct);
        if (provider is null)
        {
            return;
        }

        var ratings = await db.Reviews.Where(r => r.ProviderId == providerId && r.Status == ReviewStatus.Published).Select(r => r.Rating).ToListAsync(ct);
        provider.SetRating(ratings.Count == 0 ? 0 : ratings.Average(), ratings.Count);
    }
}
