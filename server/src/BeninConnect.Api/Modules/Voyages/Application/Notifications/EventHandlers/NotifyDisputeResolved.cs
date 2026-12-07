using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Voyages.Application;

public sealed class NotifyDisputeResolved(VoyagesNotifier notifier) : IDomainEventHandler<DisputeResolved>
{
    public async Task Handle(DisputeResolved e, CancellationToken ct)
    {
        var b = e.Booking;
        foreach (var user in new[] { b.SenderId, b.TravelerId })
        {
            await notifier.NotifyAsync(user, "Litige tranché", $"Décision : {VoyagesFormat.Outcome(e.Outcome)}. {b.ResolutionNote}", b.ConversationId, ct);
        }
    }
}
