using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Voyages.Application.Abstractions;
using BeninConnect.Shared.Application.IntegrationEvents;

namespace BeninConnect.Modules.Voyages.Application.Notifications.EventHandlers;

public sealed class NotifyBookingDisputed(VoyagesNotifier notifier) : IDomainEventHandler<BookingDisputed>
{
    public Task Handle(BookingDisputed e, CancellationToken ct)
    {
        var b = e.Booking;
        var other = e.ActorId == b.SenderId ? b.TravelerId : b.SenderId;
        return notifier.NotifyAsync(other, "Litige ouvert",
            "Un litige est ouvert sur votre réservation. L'équipe BéninConnect va examiner la situation.", b.ConversationId, ct);
    }
}
