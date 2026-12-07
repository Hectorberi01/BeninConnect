using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Voyages.Application.Abstractions;
using BeninConnect.Modules.Voyages.Application.Commands;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Voyages.Application.Bookings.Handlers;

public sealed class DisputeBookingHandler(IVoyagesDb db, ICurrentUser me, TimeProvider clock, BookingStore bookingStore, BookingViews bookingViews) : IRequestHandler<DisputeBookingCommand, BookingDto>
{
    public async Task<BookingDto> Handle(DisputeBookingCommand c, CancellationToken ct)
    {
        var (trip, booking) = await bookingStore.LoadAsync(c.Id, ct);
        booking.Dispute(me.Id, c.Reason, clock.GetUtcNow());
        await db.SaveChangesAsync(ct);
        return await bookingViews.DescribeAsync(booking, trip, ct);
    }
}
