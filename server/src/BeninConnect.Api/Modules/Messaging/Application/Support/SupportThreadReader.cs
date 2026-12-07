using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Messaging.Application.Conversations;
using BeninConnect.Modules.Messaging.Application.Dtos;

namespace BeninConnect.Modules.Messaging.Application.Support;

/// <summary>Fil de support complet : membre, compte officiel, messages.</summary>
public sealed class SupportThreadReader(IMessagingDb db, IMemberDirectory memberDirectory, SupportConversations supportConversations, MessageViews messageViews)
{
    public async Task<SupportThreadDto> ReadAsync(Guid conversationId, CancellationToken ct)
    {
        var (conversation, official) = await supportConversations.LoadAsync(conversationId, ct);
        var memberId = SupportConversations.Member(conversation, official);
        var member = (await memberDirectory.GetUsersAsync([memberId], ct)).GetValueOrDefault(memberId) ?? throw new NotFoundException("Membre");
        var messages = await db.Messages.AsNoTracking().Include(m => m.Reactions)
            .Where(m => m.ConversationId == conversation.Id).OrderBy(m => m.SentAt).ToListAsync(ct);
        return new SupportThreadDto(conversation.Id, member, official, await messageViews.ToDtosAsync(messages, ct));
    }
}
