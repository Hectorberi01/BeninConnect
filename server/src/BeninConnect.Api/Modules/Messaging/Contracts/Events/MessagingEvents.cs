using BeninConnect.Shared.Application;
using BeninConnect.Shared.Application.IntegrationEvents;

namespace BeninConnect.Modules.Messaging.Contracts.Events;

public sealed record MessageSent(Guid ConversationId, Guid SenderId, IReadOnlyList<Guid> RecipientIds, string Excerpt) : IIntegrationEvent;
