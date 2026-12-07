using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Voyages.Application;

public sealed class CancelTripHandler(ICurrentUser me, TimeProvider clock, TripStore tripStore, TripViews tripViews) : IRequestHandler<CancelTripCommand, TripDetailDto>
{
    public async Task<TripDetailDto> Handle(CancelTripCommand c, CancellationToken ct)
    {
        var trip = await tripStore.OwnTripAsync(c.Id, ct);
        trip.Cancel(me.Id, clock.GetUtcNow()); // BookingCancelledByTrip : chaque expéditeur est prévenu
        await tripStore.SaveAsync(ct);

        return await tripViews.DetailAsync(trip, ct);
    }
}
