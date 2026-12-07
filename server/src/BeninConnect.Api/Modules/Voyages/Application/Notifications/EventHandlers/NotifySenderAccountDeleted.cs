using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Voyages.Application;

public sealed class NotifySenderAccountDeleted(BookingTrips trips, VoyagesNotifier notifier) : IDomainEventHandler<BookingCancelledBySenderDeletion>
{
    public async Task Handle(BookingCancelledBySenderDeletion e, CancellationToken ct)
    {
        var (b, trip) = (e.Booking, await trips.OfAsync(e.Booking, ct));
        await notifier.NotifyAsync(b.TravelerId, "Réservation annulée",
            $"Un expéditeur a supprimé son compte : sa réservation sur {VoyagesFormat.Route(trip)} est annulée.", null, ct);
    }
}
