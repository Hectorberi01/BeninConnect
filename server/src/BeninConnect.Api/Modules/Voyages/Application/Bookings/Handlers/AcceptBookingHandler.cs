using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Messaging.Contracts;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Voyages.Application.Abstractions;
using BeninConnect.Modules.Voyages.Application.Commands;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Voyages.Application.Bookings.Handlers;

public sealed class AcceptBookingHandler(IMemberRelations memberRelations, IMessagingModule messaging, ICurrentUser me, TimeProvider clock, BookingStore bookingStore, BookingViews bookingViews) : IRequestHandler<AcceptBookingCommand, BookingDto>
{
    public async Task<BookingDto> Handle(AcceptBookingCommand c, CancellationToken ct)
    {
        var (trip, booking) = await bookingStore.LoadAsync(c.Id, ct);
        if ((await memberRelations.GetBlockedRelationsAsync(me.Id, ct)).Contains(booking.SenderId))
        {
            throw new DomainException("Vous ne pouvez plus échanger avec ce membre.");
        }

        trip.Accept(booking.Id, me.Id, clock.GetUtcNow());
        await bookingStore.SaveAsync(ct);

        // La conversation directe s'ouvre avec un message du voyageur (refusé si l'un a bloqué l'autre)
        var text = $"Réservation de {booking.WeightKg:0.#} kg acceptée pour le voyage {VoyagesFormat.Route(trip)} du {trip.DepartureDate:dd/MM/yyyy}. " +
                   "Convenons ici du lieu et de l'heure de remise. Le colis sera ouvert et vérifié à la remise.";
        booking.AttachConversation(await messaging.SendDirectAsync(trip.TravelerId, booking.SenderId, text, notifyRecipient: false, ct)); // l'expéditeur est prévenu
        await bookingStore.SaveAsync(ct);
        return await bookingViews.DescribeAsync(booking, trip, ct);
    }
}
