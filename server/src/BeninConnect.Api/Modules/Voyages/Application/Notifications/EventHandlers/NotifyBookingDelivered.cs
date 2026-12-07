using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Voyages.Application;

public sealed class NotifyBookingDelivered(BookingTrips trips, VoyagesNotifier notifier) : IDomainEventHandler<BookingDelivered>
{
    public async Task Handle(BookingDelivered e, CancellationToken ct)
    {
        var (b, trip) = (e.Booking, await trips.OfAsync(e.Booking, ct));
        await notifier.NotifyAsync(b.SenderId, "Colis livré",
            $"Votre colis est arrivé ({VoyagesFormat.Route(trip)}). Laissez un avis sur le voyageur.", b.ConversationId, ct);
    }
}
