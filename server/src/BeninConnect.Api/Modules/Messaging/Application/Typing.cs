using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Messaging.Application;

/// <summary>Autres participants à prévenir de « en train d'écrire » ; vide si l'utilisateur n'est pas dans la discussion.</summary>
public sealed record GetTypingRecipientsQuery(Guid ConversationId, Guid UserId) : IQuery<IReadOnlyList<Guid>>;

public sealed class GetTypingRecipientsHandler(IMessagingDb db) : IRequestHandler<GetTypingRecipientsQuery, IReadOnlyList<Guid>>
{
    public async Task<IReadOnlyList<Guid>> Handle(GetTypingRecipientsQuery q, CancellationToken ct) =>
        await db.Conversations.AsNoTracking()
            .Where(c => c.Id == q.ConversationId && c.Participants.Any(p => p.UserId == q.UserId))
            .SelectMany(c => c.Participants).Where(p => p.UserId != q.UserId).Select(p => p.UserId).ToListAsync(ct);
}
