using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Voyages.Application;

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
