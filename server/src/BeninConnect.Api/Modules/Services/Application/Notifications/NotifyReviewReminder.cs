using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Services.Application;

public sealed class NotifyReviewReminder(ServicesNotifier notifier) : IDomainEventHandler<ReviewReminderDue>
{
    public Task Handle(ReviewReminderDue e, CancellationToken ct) =>
        notifier.NotifyAsync(e.Request.ClientId, "Comment s'est passée votre prestation ?", "Laissez un avis vérifié pour aider les autres membres.",
            e.Request.ConversationId, ct);
}
