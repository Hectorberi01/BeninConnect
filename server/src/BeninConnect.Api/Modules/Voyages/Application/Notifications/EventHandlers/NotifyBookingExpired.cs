using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Voyages.Application;

public sealed class NotifyBookingExpired(BookingTrips trips, VoyagesNotifier notifier) : IDomainEventHandler<BookingExpired>
{
    public async Task Handle(BookingExpired e, CancellationToken ct)
    {
        var (b, trip) = (e.Booking, await trips.OfAsync(e.Booking, ct));
        await notifier.NotifyAsync(b.SenderId, "Demande expirée",
            $"Le voyageur n'a pas répondu avant son départ ({VoyagesFormat.Route(trip)}). Cherchez un autre trajet.", null, ct);
    }
}
