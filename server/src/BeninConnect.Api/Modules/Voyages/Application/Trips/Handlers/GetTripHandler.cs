using BeninConnect.Shared.Application;
using BeninConnect.Modules.Voyages.Application.Queries;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Voyages.Application.Trips.Handlers;

public sealed class GetTripHandler(TripStore tripStore, TripViews tripViews) : IRequestHandler<GetTripQuery, TripDetailDto>
{
    public async Task<TripDetailDto> Handle(GetTripQuery q, CancellationToken ct)
    {
        var trip = await tripStore.VisibleTripAsync(q.Id, ct);
        return await tripViews.DetailAsync(trip, ct);
    }
}
