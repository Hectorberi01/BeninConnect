using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Voyages.Application;

public sealed class CancelBookingHandler(ICurrentUser me, TimeProvider clock, BookingStore bookingStore, BookingViews bookingViews) : IRequestHandler<CancelBookingCommand, BookingDto>
{
    public async Task<BookingDto> Handle(CancelBookingCommand c, CancellationToken ct)
    {
        var (trip, booking) = await bookingStore.LoadAsync(c.Id, ct);
        trip.CancelBooking(booking.Id, me.Id, clock.GetUtcNow());
        await bookingStore.SaveAsync(ct);
        return await bookingViews.DescribeAsync(booking, trip, ct);
    }
}
