using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Messaging.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Messaging.Application.Conversations;

namespace BeninConnect.Modules.Messaging.Application.Support;

/// <summary>Discussions du compte officiel (support) et membre concerné.</summary>
public sealed class SupportConversations(IMessagingDb db, IOfficialAccount officialAccount)
{
    /// <summary>Discussions du compte officiel uniquement (404 sinon).</summary>
    public async Task<(Conversation Conversation, Guid Official)> LoadAsync(Guid id, CancellationToken ct)
    {
        var official = await officialAccount.GetOfficialAccountAsync(ct);
        var conversation = await db.Conversations.Include(c => c.Participants).FirstOrDefaultAsync(c => c.Id == id, ct);
        return conversation is not null && conversation.Includes(official) ? (conversation, official) : throw new NotFoundException("Discussion");
    }

    public static Guid Member(Conversation c, Guid official) => c.Participants.Select(p => p.UserId).FirstOrDefault(id => id != official);
}
