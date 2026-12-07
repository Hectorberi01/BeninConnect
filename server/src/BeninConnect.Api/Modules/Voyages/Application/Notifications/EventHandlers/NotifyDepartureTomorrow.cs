using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Voyages.Application.Abstractions;
using BeninConnect.Modules.Voyages.Domain.Enums;
using BeninConnect.Shared.Application.IntegrationEvents;

namespace BeninConnect.Modules.Voyages.Application.Notifications.EventHandlers;

public sealed class NotifyDepartureTomorrow(VoyagesNotifier notifier) : IDomainEventHandler<DepartureTomorrow>
{
    public async Task Handle(DepartureTomorrow e, CancellationToken ct)
    {
        var trip = e.Trip;
        var accepted = trip.Bookings.Where(b => b.Status == BookingStatus.Accepted).ToList();
        await notifier.NotifyAsync(trip.TravelerId, "Départ demain",
            accepted.Count == 0
                ? $"Votre voyage {VoyagesFormat.Route(trip)} part demain."
                : $"{accepted.Count} colis à récupérer pour {VoyagesFormat.Route(trip)}. Ouvrez et vérifiez chaque colis à la remise.", null, ct);
        foreach (var booking in accepted)
        {
            await notifier.NotifyAsync(booking.SenderId, "Le voyageur part demain",
                $"Remettez votre colis ouvert pour {VoyagesFormat.Route(trip)} et transmettez le code de remise à votre destinataire.", booking.ConversationId, ct);
        }
    }
}
