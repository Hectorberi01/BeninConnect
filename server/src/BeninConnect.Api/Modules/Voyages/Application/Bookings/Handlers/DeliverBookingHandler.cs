using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Voyages.Application.Abstractions;
using BeninConnect.Modules.Voyages.Application.Commands;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Voyages.Application.Bookings.Handlers;

public sealed class DeliverBookingHandler(IVoyagesDb db, IPasswordHasher hasher, ICurrentUser me, TimeProvider clock, BookingStore bookingStore, BookingViews bookingViews) : IRequestHandler<DeliverBookingCommand, BookingDto>
{
    public async Task<BookingDto> Handle(DeliverBookingCommand c, CancellationToken ct)
    {
        var (trip, booking) = await bookingStore.LoadAsync(c.Id, ct);
        var attempt = booking.AttemptDelivery(me.Id, c.Code, hasher.Verify, clock.GetUtcNow());

        // Essai raté compté (et notification de blocage écrite) avant de répondre, même si une exception suit
        await db.SaveChangesAsync(ct);
        if (attempt.Failure is { } failure)
        {
            throw new DomainException(failure);
        }

        return await bookingViews.DescribeAsync(booking, trip, ct);
    }
}
