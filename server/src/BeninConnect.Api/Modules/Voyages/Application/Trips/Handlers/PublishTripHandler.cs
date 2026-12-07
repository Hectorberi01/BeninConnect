using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Voyages.Application;

public sealed class PublishTripHandler(IVoyagesDb db, ICurrentUser me, TimeProvider clock, TripAlerts tripAlerts, TripViews tripViews) : IRequestHandler<PublishTripCommand, TripDetailDto>
{
    public async Task<TripDetailDto> Handle(PublishTripCommand c, CancellationToken ct)
    {
        var now = clock.GetUtcNow();
        if (await db.Trips.CountAsync(t => t.TravelerId == me.Id && t.CreatedAt > now.AddDays(-1), ct) >= VoyageRules.MaxTripsPerDay)
        {
            throw new DomainException($"Limite atteinte : {VoyageRules.MaxTripsPerDay} trajets par jour.");
        }

        var trip = Trip.Create(me.Id, c.Details, now);
        db.Trips.Add(trip);
        await db.SaveChangesAsync(ct);
        await tripAlerts.NotifyAlertsAsync(trip, ct);
        return await tripViews.DetailAsync(trip, ct);
    }
}
