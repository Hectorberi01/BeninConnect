using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Messaging.Application.Conversations;
using BeninConnect.Shared.Application.ScheduledTasks;

namespace BeninConnect.Modules.Messaging.Application;

/// <summary>Membres encore présents dans ce module : mêmes colonnes que celles effacées par DeleteMemberConversations.</summary>
public sealed class MessagingMemberReferences(IMessagingDb db) : IMemberReferences
{
    public async Task<IReadOnlyCollection<Guid>> MemberIdsAsync(CancellationToken ct) =>
    [
        .. await db.Conversations.SelectMany(c => c.Participants).Select(p => p.UserId).Distinct().ToListAsync(ct)
    ];
}
