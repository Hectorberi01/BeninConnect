using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Voyages.Application;

public sealed class GetTripHandler(TripStore tripStore, TripViews tripViews) : IRequestHandler<GetTripQuery, TripDetailDto>
{
    public async Task<TripDetailDto> Handle(GetTripQuery q, CancellationToken ct)
    {
        var trip = await tripStore.VisibleTripAsync(q.Id, ct);
        return await tripViews.DetailAsync(trip, ct);
    }
}
