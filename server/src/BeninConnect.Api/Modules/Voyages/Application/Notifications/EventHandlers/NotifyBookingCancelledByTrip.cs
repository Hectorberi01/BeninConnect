using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Voyages.Application.Abstractions;
using BeninConnect.Shared.Application.IntegrationEvents;

namespace BeninConnect.Modules.Voyages.Application.Notifications.EventHandlers;

public sealed class NotifyBookingCancelledByTrip(BookingTrips trips, VoyagesNotifier notifier) : IDomainEventHandler<BookingCancelledByTrip>
{
    public async Task Handle(BookingCancelledByTrip e, CancellationToken ct)
    {
        var (b, trip) = (e.Booking, await trips.OfAsync(e.Booking, ct));
        await notifier.NotifyAsync(b.SenderId, "Trajet annulé",
            $"Le voyage {VoyagesFormat.Route(trip)} du {VoyagesFormat.Day(trip.DepartureDate)} est annulé : votre réservation aussi.", b.ConversationId, ct);
    }
}
