using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Voyages.Application.Abstractions;
using BeninConnect.Modules.Voyages.Application.Bookings;
using BeninConnect.Modules.Voyages.Application.Queries;
using BeninConnect.Modules.Voyages.Domain.Enums;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Voyages.Application.Trips.Handlers;

public sealed class GetMyTripsHandler(IVoyagesDb db, ICurrentUser me, TripViews tripViews, BookingViews bookingViews) : IRequestHandler<GetMyTripsQuery, IReadOnlyList<MyTripDto>>
{
    public async Task<IReadOnlyList<MyTripDto>> Handle(GetMyTripsQuery q, CancellationToken ct)
    {
        var trips = await db.Trips.AsNoTracking().Include(t => t.Bookings).Where(t => t.TravelerId == me.Id)
            .OrderByDescending(t => t.DepartureDate).Take(100).ToListAsync(ct);
        var bookings = trips.SelectMany(t => t.Bookings).ToList();
        var described = await bookingViews.DescribeAsync(me.Id, bookings, trips, ct);
        var result = new List<MyTripDto>();
        foreach (var trip in trips)
        {
            var list = described.Where(b => b.TripId == trip.Id).OrderBy(b => b.Status == BookingStatus.Pending ? 0 : 1).ThenByDescending(b => b.CreatedAt).ToList();
            result.Add(new MyTripDto(await tripViews.DetailAsync(trip, ct), list, list.Count(b => b.Status == BookingStatus.Pending)));
        }

        return result;
    }
}
