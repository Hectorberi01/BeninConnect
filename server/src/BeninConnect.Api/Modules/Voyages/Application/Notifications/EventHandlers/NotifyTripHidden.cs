using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Voyages.Application;

public sealed class NotifyTripHidden(VoyagesNotifier notifier) : IDomainEventHandler<TripHiddenByAdmin>
{
    public Task Handle(TripHiddenByAdmin e, CancellationToken ct) =>
        notifier.NotifyAsync(e.Trip.TravelerId, "Votre trajet est masqué", e.Trip.HiddenNote ?? string.Empty, null, ct);
}
