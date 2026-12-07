using BeninConnect.Shared.Application;
using BeninConnect.Modules.Messaging.Application.Dtos;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Messaging.Application.Queries;

public sealed record GetSupportConversationsQuery(bool UnreadOnly) : IQuery<IReadOnlyList<SupportConversationDto>>;

public sealed record GetSupportThreadQuery(Guid ConversationId) : IQuery<SupportThreadDto>;

public sealed record GetSupportUnreadCountQuery : IQuery<CountDto>;
