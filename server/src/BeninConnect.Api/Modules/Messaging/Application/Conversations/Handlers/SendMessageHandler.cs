using BeninConnect.Modules.Feed.Contracts;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Messaging.Application.Commands;
using BeninConnect.Modules.Messaging.Application.Dtos;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Messaging.Application.Conversations.Handlers;

public sealed class SendMessageHandler(IMessagingDb db, IPostVisibility postVisibility, ICurrentUser me, TimeProvider clock, ConversationStore conversationStore, ConversationBroadcaster broadcaster) : IRequestHandler<SendMessageCommand, MessageDto>
{
    public async Task<MessageDto> Handle(SendMessageCommand request, CancellationToken ct)
    {
        var conversation = await conversationStore.LoadWritableAsync(request.ConversationId, ct);
        if (request.PostId is { } postId && !await postVisibility.CanSeePostAsync(postId, ct))
        {
            throw new NotFoundException("Publication");
        }

        var replyTo = await conversationStore.ReplyTargetAsync(conversation, request.ReplyToId, ct);
        var message = conversation.Post(Guid.NewGuid(), me.Id, request.Content, clock.GetUtcNow(), sharedPostId: request.PostId, replyTo: replyTo);
        db.Messages.Add(message);
        await broadcaster.NotifyRecipientsAsync(conversation, message, ct);
        await db.SaveChangesAsync(ct);
        return await broadcaster.BroadcastAsync(conversation, message, ct);
    }
}
