using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Voyages.Application;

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
