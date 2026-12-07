using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Voyages.Application.Abstractions;
using BeninConnect.Modules.Voyages.Application.Bookings;
using BeninConnect.Shared.Application.IntegrationEvents;

namespace BeninConnect.Modules.Voyages.Application.Notifications.EventHandlers;

public sealed class NotifyBookingCancelled(BookingTrips trips, BookingViews views, VoyagesNotifier notifier) : IDomainEventHandler<BookingCancelled>
{
    public async Task Handle(BookingCancelled e, CancellationToken ct)
    {
        var (b, trip) = (e.Booking, await trips.OfAsync(e.Booking, ct));
        var other = e.ActorId == b.SenderId ? b.TravelerId : b.SenderId;
        await notifier.NotifyAsync(other, "Réservation annulée",
            $"{await views.NameAsync(e.ActorId, ct)} a annulé la réservation de {b.WeightKg:0.#} kg ({VoyagesFormat.Route(trip)}).", b.ConversationId, ct);
    }
}
