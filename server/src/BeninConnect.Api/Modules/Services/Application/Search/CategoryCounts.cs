using BeninConnect.Modules.Services.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Modules.Services.Domain.Enums;

namespace BeninConnect.Modules.Services.Application.Search;

/// <summary>Comptages du catalogue (lecture seule).</summary>
public sealed class CategoryCounts(IServicesDb db)
{
    /// <summary>Prestataires actifs par catégorie (une catégorie parente compte ceux de ses sous-catégories).</summary>
    public async Task<Dictionary<Guid, int>> ActiveProvidersByCategoryAsync(CancellationToken ct)
    {
        var pairs = await db.Offerings.AsNoTracking()
            .Where(o => o.IsActive && o.HiddenReason == HiddenReason.None)
            .Join(db.Providers.Where(p => p.Status == ProviderStatus.Active && p.HiddenReason == HiddenReason.None), o => o.ProviderId, p => p.Id,
                (o, p) => new { o.CategoryId, p.Id })
            .Distinct().ToListAsync(ct);
        var parents = await db.Categories.AsNoTracking().Where(c => c.ParentId != null).ToDictionaryAsync(c => c.Id, c => c.ParentId!.Value, ct);
        return pairs.SelectMany(x => parents.TryGetValue(x.CategoryId, out var parent) ? [(x.CategoryId, x.Id), (parent, x.Id)] : new[] { (x.CategoryId, x.Id) })
            .Distinct().GroupBy(x => x.Item1).ToDictionary(g => g.Key, g => g.Count());
    }
}
