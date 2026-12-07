using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Messaging.Application;

public sealed class GetMessagesHandler(IMessagingDb db, ICurrentUser me, ConversationStore conversationStore, MessageViews messageViews) : IRequestHandler<GetMessagesQuery, IReadOnlyList<MessageDto>>
{
    public async Task<IReadOnlyList<MessageDto>> Handle(GetMessagesQuery request, CancellationToken ct)
    {
        var conversation = await conversationStore.LoadMineAsync(request.ConversationId, ct);
        var since = conversation.ClearedAtFor(me.Id) ?? DateTimeOffset.MinValue;
        var messages = await db.Messages.AsNoTracking().Include(m => m.Reactions)
            .Where(m => m.ConversationId == request.ConversationId && m.SentAt > since)
            .OrderBy(m => m.SentAt).ToListAsync(ct);
        return await messageViews.ToDtosAsync(messages, ct);
    }
}
