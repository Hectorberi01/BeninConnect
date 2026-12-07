using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Voyages.Application;

public sealed class GetBookingHandler(BookingStore bookingStore, BookingViews bookingViews) : IRequestHandler<GetBookingQuery, BookingDto>
{
    public async Task<BookingDto> Handle(GetBookingQuery q, CancellationToken ct)
    {
        var (trip, booking) = await bookingStore.LoadAsync(q.Id, ct);
        return await bookingViews.DescribeAsync(booking, trip, ct);
    }
}
