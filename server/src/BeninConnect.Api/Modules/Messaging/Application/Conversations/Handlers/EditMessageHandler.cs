using BeninConnect.Shared.Application;
using BeninConnect.Modules.Messaging.Application.Commands;
using BeninConnect.Modules.Messaging.Application.Dtos;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Messaging.Application.Conversations.Handlers;

public sealed class EditMessageHandler(ICurrentUser me, TimeProvider clock, MessageEditor messageEditor) : IRequestHandler<EditMessageCommand, MessageDto>
{
    public Task<MessageDto> Handle(EditMessageCommand request, CancellationToken ct) =>
        messageEditor.ChangeAsync(request.ConversationId, request.MessageId, m => m.Edit(me.Id, request.Content, clock.GetUtcNow()), ct);
}
