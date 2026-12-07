using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Shared.Application.IntegrationEvents;

namespace BeninConnect.Modules.Services.Application.Notifications;

public sealed class NotifyReviewReminder(ServicesNotifier notifier) : IDomainEventHandler<ReviewReminderDue>
{
    public Task Handle(ReviewReminderDue e, CancellationToken ct) =>
        notifier.NotifyAsync(e.Request.ClientId, "Comment s'est passée votre prestation ?", "Laissez un avis vérifié pour aider les autres membres.",
            e.Request.ConversationId, ct);
}
