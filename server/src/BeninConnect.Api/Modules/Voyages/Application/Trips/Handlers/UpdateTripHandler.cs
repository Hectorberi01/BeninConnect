using BeninConnect.Shared.Application;
using BeninConnect.Modules.Voyages.Application.Commands;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Voyages.Application.Trips.Handlers;

public sealed class UpdateTripHandler(ICurrentUser me, TimeProvider clock, TripStore tripStore, TripViews tripViews) : IRequestHandler<UpdateTripCommand, TripDetailDto>
{
    public async Task<TripDetailDto> Handle(UpdateTripCommand c, CancellationToken ct)
    {
        var trip = await tripStore.OwnTripAsync(c.Id, ct);
        trip.Update(me.Id, c.Details, clock.GetUtcNow());
        await tripStore.SaveAsync(ct);
        return await tripViews.DetailAsync(trip, ct);
    }
}
