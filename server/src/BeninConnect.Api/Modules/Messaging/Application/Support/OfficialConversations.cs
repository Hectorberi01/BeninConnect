using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Messaging.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Messaging.Application.Conversations;
using BeninConnect.Modules.Messaging.Application.Dtos;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Messaging.Application.Support;

/// <summary>Discussion d'un membre avec le compte officiel (support), créée au besoin.</summary>
public sealed class OfficialConversations(IMessagingDb db, IOfficialAccount officialAccount, TimeProvider clock)
{
    public async Task<ConversationDto> OpenAsync(Guid memberId, CancellationToken ct)
    {
        var official = await officialAccount.GetOfficialAccountAsync(ct);
        if (official == memberId)
        {
            throw new DomainException("Le compte officiel ne peut pas s'écrire à lui-même.");
        }

        var existing = await db.Conversations.AsNoTracking().Include(c => c.Participants)
            .Where(c => c.Participants.Count == 2 && c.Participants.Any(p => p.UserId == memberId) && c.Participants.Any(p => p.UserId == official))
            .FirstOrDefaultAsync(ct);
        if (existing is not null)
        {
            return existing.ToDto();
        }

        var conversation = Conversation.CreateDirect(Guid.NewGuid(), memberId, official, clock.GetUtcNow());
        db.Conversations.Add(conversation);
        await db.SaveChangesAsync(ct);
        return conversation.ToDto();
    }
}
