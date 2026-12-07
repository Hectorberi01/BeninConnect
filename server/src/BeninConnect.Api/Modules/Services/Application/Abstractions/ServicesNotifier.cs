using BeninConnect.Modules.Notifications.Contracts;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Services.Application;

/// <summary>Notifications envoyées aux membres par le module.</summary>
public sealed class ServicesNotifier(IEventBus bus)
{
    public Task NotifyAsync(Guid userId, string title, string body, Guid? conversationId, CancellationToken ct) =>
        bus.PublishAsync(new NotificationRequested(userId, "System", title, Text.Excerpt(body, 160),
            conversationId is null ? "None" : "Conversation", conversationId), ct);
}
