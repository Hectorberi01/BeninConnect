using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Messaging.Application;

public sealed class DeleteMessageHandler(ICurrentUser me, MessageEditor messageEditor) : IRequestHandler<DeleteMessageCommand, MessageDto>
{
    public Task<MessageDto> Handle(DeleteMessageCommand request, CancellationToken ct)
    {
        string? file = null;
        return messageEditor.ChangeAsync(request.ConversationId, request.MessageId, m => file = m.Delete(me.Id), ct,
            () => file is null ? null : new AttachmentsReleased([file]));
    }
}
