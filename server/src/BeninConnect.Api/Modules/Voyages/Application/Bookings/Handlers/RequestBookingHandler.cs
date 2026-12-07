using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Voyages.Application.Abstractions;
using BeninConnect.Modules.Voyages.Application.Commands;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Voyages.Application.Bookings.Handlers;

public sealed class RequestBookingHandler(IVoyagesDb db, IMemberRelations memberRelations, ICurrentUser me, TimeProvider clock, BookingStore bookingStore, BookingViews bookingViews) : IRequestHandler<RequestBookingCommand, BookingDto>
{
    public async Task<BookingDto> Handle(RequestBookingCommand c, CancellationToken ct)
    {
        var now = clock.GetUtcNow();
        var trip = await db.Trips.Include(t => t.Bookings).FirstOrDefaultAsync(t => t.Id == c.TripId, ct) ?? throw new NotFoundException("Trajet");
        if (trip.TravelerId != me.Id && (!trip.IsVisible || (await memberRelations.GetBlockedRelationsAsync(me.Id, ct)).Contains(trip.TravelerId)))
        {
            throw new NotFoundException("Trajet");
        }

        if (await db.Bookings.CountAsync(b => b.SenderId == me.Id && b.CreatedAt > now.AddDays(-1), ct) >= VoyageRules.MaxBookingRequestsPerDay)
        {
            throw new DomainException($"Limite atteinte : {VoyageRules.MaxBookingRequestsPerDay} demandes de réservation par jour.");
        }

        var booking = trip.RequestBooking(me.Id, c.WeightKg, c.Category, c.Description, c.Certified, now); // BookingRequested : le voyageur est prévenu
        await bookingStore.SaveAsync(ct);
        return await bookingViews.DescribeAsync(booking, trip, ct);
    }
}
