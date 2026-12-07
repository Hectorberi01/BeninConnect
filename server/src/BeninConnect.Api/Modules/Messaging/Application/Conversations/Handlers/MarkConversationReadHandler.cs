using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Messaging.Application.Commands;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Messaging.Application.Conversations.Handlers;

public sealed class MarkConversationReadHandler(IMessagingDb db, IChatNotifier live, ICurrentUser me, ConversationStore conversationStore) : IRequestHandler<MarkConversationReadCommand, int>
{
    public async Task<int> Handle(MarkConversationReadCommand request, CancellationToken ct)
    {
        var conversation = await conversationStore.LoadMineAsync(request.ConversationId, ct);
        var unread = await db.Messages
            .Where(m => m.ConversationId == request.ConversationId && m.SenderId != me.Id && !m.IsRead)
            .ToListAsync(ct);

        foreach (var message in unread)
        {
            message.MarkRead();
        }

        await db.SaveChangesAsync(ct);
        if (unread.Count > 0)
        {
            await live.ConversationReadAsync(conversation.ParticipantIds(), conversation.Id, me.Id, ct);
        }

        return unread.Count;
    }
}
