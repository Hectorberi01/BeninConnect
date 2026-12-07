using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Messaging.Application;

public sealed record GetSupportConversationsQuery(bool UnreadOnly) : IQuery<IReadOnlyList<SupportConversationDto>>;

public sealed record GetSupportThreadQuery(Guid ConversationId) : IQuery<SupportThreadDto>;

public sealed record GetSupportUnreadCountQuery : IQuery<CountDto>;
