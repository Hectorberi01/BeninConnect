using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Voyages.Application;

public sealed class NotifyBookingAccepted(BookingTrips trips, VoyagesNotifier notifier) : IDomainEventHandler<BookingConversationOpened>
{
    public async Task Handle(BookingConversationOpened e, CancellationToken ct)
    {
        var (b, trip) = (e.Booking, await trips.OfAsync(e.Booking, ct));
        await notifier.NotifyAsync(b.SenderId, "Réservation acceptée",
            $"{b.WeightKg:0.#} kg réservés sur {VoyagesFormat.Route(trip)} le {VoyagesFormat.Day(trip.DepartureDate)}. Générez le code de remise pour votre destinataire.",
            b.ConversationId, ct);
    }
}
