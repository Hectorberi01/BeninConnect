using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Voyages.Application.Commands;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Voyages.Application.Bookings.Handlers;

public sealed class DeclineBookingHandler(ICurrentUser me, TimeProvider clock, BookingStore bookingStore, BookingViews bookingViews) : IRequestHandler<DeclineBookingCommand, BookingDto>
{
    public async Task<BookingDto> Handle(DeclineBookingCommand c, CancellationToken ct)
    {
        var (trip, booking) = await bookingStore.LoadAsync(c.Id, ct);
        trip.Decline(booking.Id, me.Id, c.Reason, clock.GetUtcNow());
        await bookingStore.SaveAsync(ct);
        return await bookingViews.DescribeAsync(booking, trip, ct);
    }
}
