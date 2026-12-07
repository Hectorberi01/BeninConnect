using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Messaging.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Messaging.Application.Dtos;
using BeninConnect.Shared.Application.Common;

namespace BeninConnect.Modules.Messaging.Application.Conversations;

/// <summary>Liste des discussions vue par le membre connecté : interlocuteur, dernier message, non lus, présence.</summary>
public sealed class ConversationSummaries(IMessagingDb db, IMemberDirectory memberDirectory, IMemberRelations memberRelations, IPresence presence, ICurrentUser me)
{
    public async Task<List<ConversationSummaryDto>> BuildAsync(IReadOnlyList<Conversation> conversations, CancellationToken ct)
    {
        var ids = conversations.Select(c => c.Id).ToList();
        var otherIds = conversations.SelectMany(c => c.Participants).Select(p => p.UserId).Where(id => id != me.Id).Distinct().ToList();
        var users = await memberDirectory.GetUsersForViewerAsync(me.Id, otherIds, ct);
        var blocked = await memberRelations.GetBlockedRelationsAsync(me.Id, ct);

        // Métadonnées seulement (sans le texte chiffré) ; le dernier message visible est chargé ensuite
        var meta = await db.Messages.AsNoTracking().Where(m => ids.Contains(m.ConversationId))
            .Select(m => new { m.Id, m.ConversationId, m.SenderId, m.SentAt, m.IsRead }).ToListAsync(ct);
        var byConversation = meta.GroupBy(m => m.ConversationId).ToDictionary(g => g.Key, g => g.ToList());
        var lastIds = conversations.Select(c =>
            {
                var since = c.ClearedAtFor(me.Id) ?? DateTimeOffset.MinValue;
                return (byConversation.GetValueOrDefault(c.Id) ?? []).Where(m => m.SentAt > since).MaxBy(m => m.SentAt)?.Id;
            })
            .OfType<Guid>().ToList();
        var lastMessages = await db.Messages.AsNoTracking().Where(m => lastIds.Contains(m.Id)).ToDictionaryAsync(m => m.ConversationId, ct);

        var result = new List<ConversationSummaryDto>();
        foreach (var c in conversations)
        {
            var otherId = c.Participants.Select(p => p.UserId).FirstOrDefault(id => id != me.Id);
            if (!users.TryGetValue(otherId, out var other))
            {
                continue;
            }

            var since = c.ClearedAtFor(me.Id) ?? DateTimeOffset.MinValue;
            var list = (byConversation.GetValueOrDefault(c.Id) ?? []).Where(m => m.SentAt > since).ToList();
            result.Add(new ConversationSummaryDto(
                c.ToDto(),
                other,
                lastMessages.GetValueOrDefault(c.Id)?.ToDto(),
                list.Count(m => m.SenderId != me.Id && !m.IsRead),
                blocked.Contains(otherId),
                presence.IsOnline(otherId),
                presence.LastSeen(otherId)));
        }

        return result;
    }
}
