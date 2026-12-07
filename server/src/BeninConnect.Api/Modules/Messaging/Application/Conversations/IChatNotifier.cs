namespace BeninConnect.Modules.Messaging.Application;

/// <summary>Diffusion en temps réel aux participants connectés (SignalR) ; sans effet pour les membres hors ligne.</summary>
public interface IChatNotifier
{
    Task MessageCreatedAsync(IReadOnlyCollection<Guid> userIds, MessageDto message, CancellationToken ct);

    /// <summary>Modification, suppression ou réaction.</summary>
    Task MessageUpdatedAsync(IReadOnlyCollection<Guid> userIds, MessageDto message, CancellationToken ct);

    Task ConversationReadAsync(IReadOnlyCollection<Guid> userIds, Guid conversationId, Guid readerId, CancellationToken ct);
}
