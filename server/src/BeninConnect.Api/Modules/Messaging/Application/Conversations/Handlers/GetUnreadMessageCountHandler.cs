using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Messaging.Application;

public sealed class GetUnreadMessageCountHandler(IMessagingDb db, ICurrentUser me) : IRequestHandler<GetUnreadMessageCountQuery, CountDto>
{
    public async Task<CountDto> Handle(GetUnreadMessageCountQuery request, CancellationToken ct)
    {
        var mine = db.Conversations.SelectMany(c => c.Participants).Where(p => p.UserId == me.Id);
        return new CountDto(await db.Messages.CountAsync(m => m.SenderId != me.Id && !m.IsRead
            && mine.Any(p => p.ConversationId == m.ConversationId && (p.ClearedAt == null || m.SentAt > p.ClearedAt)), ct));
    }
}
