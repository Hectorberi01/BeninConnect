using BeninConnect.Modules.Notifications.Contracts;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Notifications.Contracts.Events;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.IntegrationEvents;

namespace BeninConnect.Modules.Services.Application.Abstractions;

/// <summary>Notifications envoyées aux membres par le module.</summary>
public sealed class ServicesNotifier(IEventBus bus)
{
    public Task NotifyAsync(Guid userId, string title, string body, Guid? conversationId, CancellationToken ct) =>
        bus.PublishAsync(new NotificationRequested(userId, "System", title, Text.Excerpt(body, 160),
            conversationId is null ? "None" : "Conversation", conversationId), ct);
}
