using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Media.Contracts.Events;
using BeninConnect.Modules.Messaging.Application.Commands;
using BeninConnect.Modules.Messaging.Application.Dtos;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Messaging.Application.Conversations.Handlers;

public sealed class DeleteMessageHandler(ICurrentUser me, MessageEditor messageEditor) : IRequestHandler<DeleteMessageCommand, MessageDto>
{
    public Task<MessageDto> Handle(DeleteMessageCommand request, CancellationToken ct)
    {
        string? file = null;
        return messageEditor.ChangeAsync(request.ConversationId, request.MessageId, m => file = m.Delete(me.Id), ct,
            () => file is null ? null : new AttachmentsReleased([file]));
    }
}
