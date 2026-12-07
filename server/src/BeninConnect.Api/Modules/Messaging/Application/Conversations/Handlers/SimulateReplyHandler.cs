using BeninConnect.Shared.Application;
using BeninConnect.Modules.Messaging.Application.Commands;
using BeninConnect.Modules.Messaging.Application.Dtos;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Messaging.Application.Conversations.Handlers;

public sealed class SimulateReplyHandler(IMessagingDb db, IChatNotifier live, ICurrentUser me, TimeProvider clock, ConversationStore conversationStore) : IRequestHandler<SimulateReplyCommand, MessageDto>
{
    public async Task<MessageDto> Handle(SimulateReplyCommand request, CancellationToken ct)
    {
        var conversation = await conversationStore.LoadMineAsync(request.ConversationId, ct);
        var other = conversation.Participants.First(p => p.UserId != me.Id).UserId;
        var message = conversation.Post(Guid.NewGuid(), other, request.Content, clock.GetUtcNow(), isSimulated: true);
        db.Messages.Add(message);
        await db.SaveChangesAsync(ct);
        var dto = message.ToDto();
        await live.MessageCreatedAsync(conversation.ParticipantIds(), dto, ct);
        return dto;
    }
}
