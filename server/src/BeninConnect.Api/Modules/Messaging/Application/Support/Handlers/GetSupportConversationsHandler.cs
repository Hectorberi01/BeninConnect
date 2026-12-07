using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Messaging.Application.Conversations;
using BeninConnect.Modules.Messaging.Application.Dtos;
using BeninConnect.Modules.Messaging.Application.Queries;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Messaging.Application.Support.Handlers;

public sealed class GetSupportConversationsHandler(IMessagingDb db, IMemberDirectory memberDirectory, IOfficialAccount officialAccount) : IRequestHandler<GetSupportConversationsQuery, IReadOnlyList<SupportConversationDto>>
{
    public async Task<IReadOnlyList<SupportConversationDto>> Handle(GetSupportConversationsQuery request, CancellationToken ct)
    {
        var official = await officialAccount.GetOfficialAccountAsync(ct);
        var conversations = await db.Conversations.AsNoTracking().Include(c => c.Participants)
            .Where(c => c.Participants.Any(p => p.UserId == official)).ToListAsync(ct);
        var ids = conversations.Select(c => c.Id).ToList();

        // Métadonnées seulement, puis le dernier message de chaque discussion
        var meta = await db.Messages.AsNoTracking().Where(m => ids.Contains(m.ConversationId))
            .Select(m => new { m.Id, m.ConversationId, m.SenderId, m.SentAt, m.IsRead }).ToListAsync(ct);
        var byConversation = meta.GroupBy(m => m.ConversationId).ToDictionary(g => g.Key, g => g.ToList());
        var lastIds = byConversation.Values.Select(list => list.MaxBy(m => m.SentAt)!.Id).ToList();
        var last = await db.Messages.AsNoTracking().Include(m => m.Reactions).Where(m => lastIds.Contains(m.Id)).ToDictionaryAsync(m => m.ConversationId, ct);

        var memberIds = conversations.Select(c => SupportConversations.Member(c, official)).ToList();
        var users = await memberDirectory.GetUsersAsync(memberIds, ct);

        return conversations
            .Where(c => byConversation.ContainsKey(c.Id) && users.ContainsKey(SupportConversations.Member(c, official)))
            .Select(c =>
            {
                var unread = byConversation[c.Id].Count(m => m.SenderId != official && !m.IsRead);
                var message = last.GetValueOrDefault(c.Id);
                return new SupportConversationDto(c.Id, users[SupportConversations.Member(c, official)], message?.ToDto(), unread, message?.SentAt ?? c.CreatedAt);
            })
            .Where(s => !request.UnreadOnly || s.UnreadCount > 0)
            .OrderByDescending(s => s.UnreadCount > 0).ThenByDescending(s => s.UpdatedAt)
            .ToList();
    }
}
