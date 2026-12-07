using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Messaging.Contracts;

public sealed record MessageSent(Guid ConversationId, Guid SenderId, IReadOnlyList<Guid> RecipientIds, string Excerpt) : IIntegrationEvent;
