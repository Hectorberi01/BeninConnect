using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Modules.Services.Domain.Reviews;
using BeninConnect.Shared.Application.IntegrationEvents;

namespace BeninConnect.Modules.Services.Application.Notifications;

public sealed class NotifyReviewPosted(ServicesNotifier notifier) : IDomainEventHandler<ReviewPosted>
{
    public Task Handle(ReviewPosted e, CancellationToken ct) =>
        notifier.NotifyAsync(e.ProviderUserId, $"Nouvel avis : {e.Review.Rating}/5", e.Review.Comment ?? "Un client a noté votre prestation.", null, ct);
}
