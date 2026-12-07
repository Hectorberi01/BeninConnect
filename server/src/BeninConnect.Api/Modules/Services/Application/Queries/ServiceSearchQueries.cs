using BeninConnect.Shared.Application;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Modules.Services.Application.Search;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Services.Application.Queries;

public sealed record SearchServicesQuery(
    Guid? CategoryId, string? Q, double? Lat, double? Lng, double? RadiusKm, string? City, bool? AtHome, double? MinRating, decimal? PriceMax,
    bool? VerifiedOnly, ServiceSort Sort, string? Cursor, int Take = 20) : IQuery<ProviderPageDto>;

public sealed record GetServiceCategoriesQuery : IQuery<IReadOnlyList<CategoryDto>>;

public sealed record GetProviderQuery(Guid Id) : IQuery<ProviderDetailDto>;

public sealed record GetProviderReviewsQuery(Guid ProviderId, string? Cursor, int Take = 10) : IQuery<ReviewPageDto>;

public sealed record GetFavoriteProvidersQuery : IQuery<IReadOnlyList<ProviderCardDto>>;

public sealed record GetServicesInfoQuery : IQuery<ServicesInfoDto>;
