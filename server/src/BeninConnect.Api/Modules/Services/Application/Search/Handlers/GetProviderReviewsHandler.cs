using BeninConnect.Shared.Application;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Modules.Services.Application.Queries;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Services.Application.Search.Handlers;

public sealed class GetProviderReviewsHandler(ServiceCatalogQueries support) : IRequestHandler<GetProviderReviewsQuery, ReviewPageDto>
{
    public async Task<ReviewPageDto> Handle(GetProviderReviewsQuery request, CancellationToken ct) =>
        await support.ReviewsAsync(request.ProviderId, OffsetCursor.Decode(request.Cursor), Math.Clamp(request.Take, 1, 50), ct);
}
