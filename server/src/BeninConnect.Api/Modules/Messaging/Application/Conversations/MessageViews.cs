using BeninConnect.Modules.Messaging.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Messaging.Application.Dtos;
using BeninConnect.Shared.Application.Common;

namespace BeninConnect.Modules.Messaging.Application.Conversations;

/// <summary>Messages prêts à afficher, avec leurs citations.</summary>
public sealed class MessageViews(IMessagingDb db)
{
    /// <summary>Messages avec leurs citations (messages cités absents de la liste chargés en une requête).</summary>
    public async Task<List<MessageDto>> ToDtosAsync(IReadOnlyList<Message> messages, CancellationToken ct)
    {
        var known = messages.GroupBy(m => m.Id).ToDictionary(g => g.Key, g => g.First());
        var missing = messages.Where(m => m.ReplyToId is { } id && !known.ContainsKey(id)).Select(m => m.ReplyToId!.Value).Distinct().ToList();
        if (missing.Count > 0)
        {
            foreach (var cited in await db.Messages.AsNoTracking().Where(m => missing.Contains(m.Id)).ToListAsync(ct))
            {
                known[cited.Id] = cited;
            }
        }

        return messages.Select(m => m.ToDto(m.ReplyToId is { } id ? known.GetValueOrDefault(id) : null)).ToList();
    }
}
