using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Voyages.Application.Abstractions;
using BeninConnect.Modules.Voyages.Application.Bookings;
using BeninConnect.Shared.Application.IntegrationEvents;

namespace BeninConnect.Modules.Voyages.Application.Notifications.EventHandlers;

public sealed class NotifyBookingRequested(BookingTrips trips, BookingViews views, VoyagesNotifier notifier) : IDomainEventHandler<BookingRequested>
{
    public async Task Handle(BookingRequested e, CancellationToken ct)
    {
        var (b, trip) = (e.Booking, await trips.OfAsync(e.Booking, ct));
        await notifier.NotifyAsync(trip.TravelerId, "Nouvelle demande de réservation",
            $"{await views.NameAsync(b.SenderId, ct)} demande {b.WeightKg:0.#} kg sur votre voyage {VoyagesFormat.Route(trip)} du {VoyagesFormat.Day(trip.DepartureDate)}.",
            null, ct);
    }
}
