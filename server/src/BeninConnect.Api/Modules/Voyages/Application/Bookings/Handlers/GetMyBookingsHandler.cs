using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Voyages.Application.Abstractions;
using BeninConnect.Modules.Voyages.Application.Queries;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Voyages.Application.Bookings.Handlers;

public sealed class GetMyBookingsHandler(IVoyagesDb db, ICurrentUser me, BookingViews bookingViews) : IRequestHandler<GetMyBookingsQuery, IReadOnlyList<BookingDto>>
{
    public async Task<IReadOnlyList<BookingDto>> Handle(GetMyBookingsQuery q, CancellationToken ct)
    {
        var bookings = await db.Bookings.AsNoTracking().Where(b => b.SenderId == me.Id).OrderByDescending(b => b.CreatedAt).Take(200).ToListAsync(ct);
        var tripIds = bookings.Select(b => b.TripId).Distinct().ToList();
        var trips = await db.Trips.AsNoTracking().Where(t => tripIds.Contains(t.Id)).ToListAsync(ct);
        return await bookingViews.DescribeAsync(me.Id, bookings, trips, ct);
    }
}
