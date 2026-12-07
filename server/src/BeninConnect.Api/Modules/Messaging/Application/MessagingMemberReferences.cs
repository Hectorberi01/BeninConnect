using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Messaging.Application;

/// <summary>Membres encore présents dans ce module : mêmes colonnes que celles effacées par DeleteMemberConversations.</summary>
public sealed class MessagingMemberReferences(IMessagingDb db) : IMemberReferences
{
    public async Task<IReadOnlyCollection<Guid>> MemberIdsAsync(CancellationToken ct) =>
    [
        .. await db.Conversations.SelectMany(c => c.Participants).Select(p => p.UserId).Distinct().ToListAsync(ct)
    ];
}
