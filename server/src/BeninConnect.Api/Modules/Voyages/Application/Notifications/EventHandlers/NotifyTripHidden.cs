using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Voyages.Application.Abstractions;
using BeninConnect.Shared.Application.IntegrationEvents;

namespace BeninConnect.Modules.Voyages.Application.Notifications.EventHandlers;

public sealed class NotifyTripHidden(VoyagesNotifier notifier) : IDomainEventHandler<TripHiddenByAdmin>
{
    public Task Handle(TripHiddenByAdmin e, CancellationToken ct) =>
        notifier.NotifyAsync(e.Trip.TravelerId, "Votre trajet est masqué", e.Trip.HiddenNote ?? string.Empty, null, ct);
}
