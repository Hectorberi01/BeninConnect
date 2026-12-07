using BeninConnect.Shared.Application;
using BeninConnect.Modules.Messaging.Application.Commands;
using BeninConnect.Modules.Messaging.Application.Dtos;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Messaging.Application.Conversations.Handlers;

public sealed class ReactToMessageHandler(ICurrentUser me, TimeProvider clock, MessageEditor messageEditor) : IRequestHandler<ReactToMessageCommand, MessageDto>
{
    public Task<MessageDto> Handle(ReactToMessageCommand request, CancellationToken ct) =>
        messageEditor.ChangeAsync(request.ConversationId, request.MessageId, m => m.React(me.Id, request.Emoji, clock.GetUtcNow()), ct);
}
