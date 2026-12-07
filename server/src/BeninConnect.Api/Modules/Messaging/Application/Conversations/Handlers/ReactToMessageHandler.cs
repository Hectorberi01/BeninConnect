using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Messaging.Application;

public sealed class ReactToMessageHandler(ICurrentUser me, TimeProvider clock, MessageEditor messageEditor) : IRequestHandler<ReactToMessageCommand, MessageDto>
{
    public Task<MessageDto> Handle(ReactToMessageCommand request, CancellationToken ct) =>
        messageEditor.ChangeAsync(request.ConversationId, request.MessageId, m => m.React(me.Id, request.Emoji, clock.GetUtcNow()), ct);
}
