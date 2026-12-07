using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Voyages.Application;

public sealed class NotifyBookingDeclined(BookingTrips trips, VoyagesNotifier notifier) : IDomainEventHandler<BookingDeclined>
{
    public async Task Handle(BookingDeclined e, CancellationToken ct)
    {
        var (b, trip) = (e.Booking, await trips.OfAsync(e.Booking, ct));
        await notifier.NotifyAsync(b.SenderId, "Réservation refusée",
            $"Le voyageur ne peut pas prendre votre colis ({VoyagesFormat.Route(trip)})." + (b.DeclineReason is null ? "" : $" Motif : {b.DeclineReason}"),
            null, ct);
    }
}
