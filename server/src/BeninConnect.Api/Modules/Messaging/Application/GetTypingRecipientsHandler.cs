using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Messaging.Application.Conversations;
using BeninConnect.Modules.Messaging.Application.Queries;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Messaging.Application;

public sealed class GetTypingRecipientsHandler(IMessagingDb db) : IRequestHandler<GetTypingRecipientsQuery, IReadOnlyList<Guid>>
{
    public async Task<IReadOnlyList<Guid>> Handle(GetTypingRecipientsQuery q, CancellationToken ct) =>
        await db.Conversations.AsNoTracking()
            .Where(c => c.Id == q.ConversationId && c.Participants.Any(p => p.UserId == q.UserId))
            .SelectMany(c => c.Participants).Where(p => p.UserId != q.UserId).Select(p => p.UserId).ToListAsync(ct);
}
