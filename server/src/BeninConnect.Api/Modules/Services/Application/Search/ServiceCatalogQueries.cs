using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Modules.Services.Domain.Enums;
using BeninConnect.Shared.Application.Common;

namespace BeninConnect.Modules.Services.Application.Search;

/// <summary>Recherche et fiches publiques. Coordonnées exactes jamais renvoyées : distance arrondie et ville seulement. Lectures communes (cartes, avis, catégories).</summary>
public sealed class ServiceCatalogQueries(IServicesDb db, IMemberDirectory memberDirectory, ICurrentUser me, TimeProvider clock)
{
    public const double DefaultRadiusKm = 25;

    public static List<CategoryDto> Tree(IReadOnlyList<ServiceCategory> categories, IReadOnlyDictionary<Guid, int> counts)
    {
        CategoryDto Map(ServiceCategory c, IReadOnlyList<CategoryDto> children) =>
            new(c.Id, c.Slug, c.Name, c.Icon, c.ParentId, c.SortOrder, c.IsActive, c.RequiresQualification, counts.GetValueOrDefault(c.Id), children);

        return categories.Where(c => c.ParentId is null || categories.All(p => p.Id != c.ParentId))
            .Select(parent => Map(parent, categories.Where(c => c.ParentId == parent.Id).Select(c => Map(c, [])).ToList()))
            .ToList();
    }

    public async Task<ReviewPageDto> ReviewsAsync(Guid providerId, int offset, int take, CancellationToken ct)
    {
        var query = db.Reviews.AsNoTracking().Where(r => r.ProviderId == providerId && r.Status == ReviewStatus.Published);
        var total = await query.CountAsync(ct);
        var reviews = await query.OrderByDescending(r => r.CreatedAt).Skip(offset).Take(take).ToListAsync(ct);
        var names = await memberDirectory.GetNamesAsync(reviews.Select(r => r.AuthorId).Distinct(), ct);
        var now = clock.GetUtcNow();
        return new ReviewPageDto(reviews.Select(r => new ReviewDto(r.Id, r.AuthorId, ShortName(names.GetValueOrDefault(r.AuthorId)), r.Rating, r.Comment,
                r.CreatedAt, r.UpdatedAt, r.ProviderReply, r.RepliedAt, true, r.AuthorId == me.Id && now <= r.CreatedAt.AddDays(ServiceRules.ReviewEditDays)))
            .ToList(), offset + take < total ? OffsetCursor.Encode(offset + take) : null, total);
    }

    /// <summary>« Afi Social » → « Afi S. » (avis publics).</summary>
    public static string ShortName(string? name)
    {
        var parts = (name ?? "Membre").Split(' ', StringSplitOptions.RemoveEmptyEntries);
        return parts.Length < 2 ? parts.FirstOrDefault() ?? "Membre" : $"{parts[0]} {char.ToUpperInvariant(parts[^1][0])}.";
    }

    public async Task<List<ProviderCardDto>> CardsAsync(IReadOnlyList<(ProviderProfile Provider, double? Distance)> page, IQueryable<ServiceOffering> offerings,
        CancellationToken ct)
    {
        var ids = page.Select(x => x.Provider.Id).ToList();
        var rows = await offerings.Where(o => ids.Contains(o.ProviderId))
            .Select(o => new { o.ProviderId, o.CategoryId, o.PriceType, o.PriceAmount, o.CreatedAt }).ToListAsync(ct);
        var categoryIds = rows.Select(o => o.CategoryId).Distinct().ToList();
        var categories = await db.Categories.AsNoTracking().Where(c => categoryIds.Contains(c.Id)).ToDictionaryAsync(c => c.Id, ct);
        var favorites = (await db.Favorites.AsNoTracking().Where(f => f.UserId == me.Id && ids.Contains(f.ProviderId)).Select(f => f.ProviderId).ToListAsync(ct))
            .ToHashSet();
        return page.Select(x =>
        {
            var own = rows.Where(o => o.ProviderId == x.Provider.Id).ToList();
            var main = own.OrderBy(o => o.CreatedAt).FirstOrDefault();
            var category = main is not null && categories.TryGetValue(main.CategoryId, out var c) ? c : null;
            var priceFrom = own.Where(o => o.PriceType != PriceType.Quote && o.PriceAmount != null).Select(o => o.PriceAmount).Min();
            var p = x.Provider;
            return new ProviderCardDto(p.Id, p.UserId, p.DisplayName, p.PhotoPath, p.City, p.Country, category?.Name ?? "Services",
                category?.Icon ?? "briefcase-outline", p.RatingAverage, p.RatingCount, priceFrom, p.Currency, p.VerificationLevel, p.ServesAtHome,
                p.HasPremises, x.Distance is { } d ? Math.Max(1, Math.Round(d)) : null, p.ResponseRate, favorites.Contains(p.Id)); // arrondi au km : pas de triangulation fine
        }).ToList();
    }
}
