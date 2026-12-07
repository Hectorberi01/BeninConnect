using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Services.Application;

public sealed class GetProviderReviewsHandler(ServiceCatalogQueries support) : IRequestHandler<GetProviderReviewsQuery, ReviewPageDto>
{
    public async Task<ReviewPageDto> Handle(GetProviderReviewsQuery request, CancellationToken ct) =>
        await support.ReviewsAsync(request.ProviderId, OffsetCursor.Decode(request.Cursor), Math.Clamp(request.Take, 1, 50), ct);
}
