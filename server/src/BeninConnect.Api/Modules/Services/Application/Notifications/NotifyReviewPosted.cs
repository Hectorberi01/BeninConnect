using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Services.Application;

public sealed class NotifyReviewPosted(ServicesNotifier notifier) : IDomainEventHandler<ReviewPosted>
{
    public Task Handle(ReviewPosted e, CancellationToken ct) =>
        notifier.NotifyAsync(e.ProviderUserId, $"Nouvel avis : {e.Review.Rating}/5", e.Review.Comment ?? "Un client a noté votre prestation.", null, ct);
}
