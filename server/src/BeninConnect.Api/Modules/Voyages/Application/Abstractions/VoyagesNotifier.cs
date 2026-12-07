using BeninConnect.Modules.Notifications.Contracts;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Notifications.Contracts.Events;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.IntegrationEvents;

namespace BeninConnect.Modules.Voyages.Application.Abstractions;

/// <summary>Notifications envoyées aux membres par le module.</summary>
public sealed class VoyagesNotifier(IEventBus bus)
{
    /// <summary>Catégorie « System » : une catégorie « Voyages » désactivable demande une évolution du module Notifications (V2).</summary>
    public Task NotifyAsync(Guid userId, string title, string body, Guid? conversationId, CancellationToken ct) =>
        bus.PublishAsync(new NotificationRequested(userId, "System", title, Text.Excerpt(body, 160),
            conversationId is null ? "None" : "Conversation", conversationId), ct);

    /// <summary>Notification qui ouvre le profil du voyageur (ses trajets y sont listés).</summary>
    public Task NotifyProfileAsync(Guid userId, string title, string body, Guid profileId, CancellationToken ct) =>
        bus.PublishAsync(new NotificationRequested(userId, "System", title, Text.Excerpt(body, 160), "Profile", profileId), ct);
}
