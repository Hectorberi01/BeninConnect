using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Voyages.Application;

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
