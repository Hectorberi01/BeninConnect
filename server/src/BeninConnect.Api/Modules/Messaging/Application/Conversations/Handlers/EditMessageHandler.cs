using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Messaging.Application;

public sealed class EditMessageHandler(ICurrentUser me, TimeProvider clock, MessageEditor messageEditor) : IRequestHandler<EditMessageCommand, MessageDto>
{
    public Task<MessageDto> Handle(EditMessageCommand request, CancellationToken ct) =>
        messageEditor.ChangeAsync(request.ConversationId, request.MessageId, m => m.Edit(me.Id, request.Content, clock.GetUtcNow()), ct);
}
