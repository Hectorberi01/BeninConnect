using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Voyages.Application.Queries;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Voyages.Application.Bookings.Handlers;

public sealed class GetBookingHandler(BookingStore bookingStore, BookingViews bookingViews) : IRequestHandler<GetBookingQuery, BookingDto>
{
    public async Task<BookingDto> Handle(GetBookingQuery q, CancellationToken ct)
    {
        var (trip, booking) = await bookingStore.LoadAsync(q.Id, ct);
        return await bookingViews.DescribeAsync(booking, trip, ct);
    }
}
