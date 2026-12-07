using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Voyages.Application;

public sealed class NotifyTripReviewPosted(VoyagesNotifier notifier) : IDomainEventHandler<TripReviewPosted>
{
    public Task Handle(TripReviewPosted e, CancellationToken ct) =>
        notifier.NotifyAsync(e.Review.TargetId, $"Nouvel avis : {e.Review.Rating}/5", e.Review.Comment ?? "Un membre a noté votre échange.", null, ct);
}
