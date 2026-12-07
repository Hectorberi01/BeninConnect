using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Modules.Services.Application.Queries;
using BeninConnect.Modules.Services.Domain.Enums;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Services.Application.Search.Handlers;

public sealed class SearchServicesHandler(IServicesDb db, IMemberRelations memberRelations, ServicesOptions options, ICurrentUser me, ServiceCatalogQueries support, ServicesConfiguration servicesConfig) : IRequestHandler<SearchServicesQuery, ProviderPageDto>
{
    public async Task<ProviderPageDto> Handle(SearchServicesQuery r, CancellationToken ct)
    {
        await servicesConfig.EnsureCatalogAsync(ct);
        var take = Math.Clamp(r.Take, 1, 50);
        var hasPoint = r.Lat is { } la && r.Lng is { } ln && la is >= -90 and <= 90 && ln is >= -180 and <= 180;
        var radius = Math.Clamp(r.RadiusKm ?? ServiceCatalogQueries.DefaultRadiusKm, 1, 500);

        // Offres listées correspondant aux critères
        var offerings = db.Offerings.AsNoTracking().Where(o => o.IsActive && o.HiddenReason == HiddenReason.None);
        if (r.CategoryId is { } categoryId)
        {
            var ids = await servicesConfig.WithChildrenAsync(categoryId, ct);
            offerings = offerings.Where(o => ids.Contains(o.CategoryId));
        }

        if (r.PriceMax is { } max)
        {
            offerings = offerings.Where(o => o.PriceType != PriceType.Quote && o.PriceAmount <= max);
        }

        // Prestataires publiés, pré-filtrés en base (rectangle autour du point, ville, critères)
        var providers = db.Providers.AsNoTracking().Where(p => p.Status == ProviderStatus.Active && p.HiddenReason == HiddenReason.None);
        if (hasPoint)
        {
            var box = ServiceRules.BoundingBox(r.Lat!.Value, r.Lng!.Value, radius);
            providers = providers.Where(p => p.Latitude >= box.MinLat && p.Latitude <= box.MaxLat && p.Longitude >= box.MinLng && p.Longitude <= box.MaxLng);
        }
        else if (!string.IsNullOrWhiteSpace(r.City))
        {
            var city = SearchText.EscapeLike(r.City.Trim()).Trim('%');
            providers = providers.Where(p => EF.Functions.ILike(p.City, city, "\\"));
        }

        if (r.AtHome == true)
        {
            providers = providers.Where(p => p.ServesAtHome);
        }

        if (r.MinRating is { } minRating)
        {
            providers = providers.Where(p => p.RatingCount > 0 && p.RatingAverage >= minRating);
        }

        if (r.VerifiedOnly == true)
        {
            providers = providers.Where(p => p.VerificationLevel == VerificationLevel.Pro);
        }

        if (Text.Like(r.Q) is { } q)
        {
            var pattern = SearchText.EscapeLike(q);
            var byText = offerings.Where(o => EF.Functions.ILike(o.Title, pattern, "\\") || EF.Functions.ILike(o.Description, pattern, "\\"));
            providers = providers.Where(p => byText.Any(o => o.ProviderId == p.Id)
                                             || (EF.Functions.ILike(p.DisplayName, pattern, "\\") && offerings.Any(o => o.ProviderId == p.Id)));
        }
        else
        {
            providers = providers.Where(p => offerings.Any(o => o.ProviderId == p.Id));
        }

        var blocked = await memberRelations.GetBlockedRelationsAsync(me.Id, ct);
        var candidates = (await providers.OrderByDescending(p => p.RatingCount).ThenBy(p => p.Id).Take(options.SearchCandidates).ToListAsync(ct))
            .Where(p => !blocked.Contains(p.UserId)).ToList();

        // Distance exacte (Haversine) et rayon d'intervention
        var scored = candidates.Select(p => (Provider: p, Distance: hasPoint ? ServiceRules.DistanceKm(r.Lat!.Value, r.Lng!.Value, p.Latitude, p.Longitude) : (double?)null))
            .Where(x => x.Distance is null || (x.Distance <= radius && (r.AtHome != true || x.Distance <= x.Provider.ServiceRadiusKm)))
            .ToList();

        var ordered = r.Sort switch
        {
            ServiceSort.Distance when hasPoint => scored.OrderBy(x => x.Distance).ThenByDescending(x => ServiceRules.Bayesian(x.Provider.RatingAverage, x.Provider.RatingCount)),
            ServiceSort.Rating => scored.OrderByDescending(x => ServiceRules.Bayesian(x.Provider.RatingAverage, x.Provider.RatingCount)).ThenBy(x => x.Distance),
            ServiceSort.Recent => scored.OrderByDescending(x => x.Provider.ApprovedAt),
            _ => scored.OrderByDescending(x => ServiceRules.Score(x.Provider.RatingAverage, x.Provider.RatingCount, x.Distance, radius, x.Provider.ResponseRate))
        };

        var offset = OffsetCursor.Decode(r.Cursor);
        var page = ordered.Skip(offset).Take(take).ToList();
        var cards = await support.CardsAsync(page.Select(x => (x.Provider, x.Distance)).ToList(), offerings, ct);
        var next = offset + take < scored.Count ? OffsetCursor.Encode(offset + take) : null;
        return new ProviderPageDto(cards, next, scored.Count);
    }
}
