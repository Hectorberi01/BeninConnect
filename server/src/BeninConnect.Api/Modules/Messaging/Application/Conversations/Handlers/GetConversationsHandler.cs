using BeninConnect.Modules.Messaging.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Messaging.Application.Dtos;
using BeninConnect.Modules.Messaging.Application.Queries;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Messaging.Application.Conversations.Handlers;

public sealed class GetConversationsHandler(IMessagingDb db, ICurrentUser me, ConversationSummaries summaries) : IRequestHandler<GetConversationsQuery, IReadOnlyList<ConversationSummaryDto>>
{
    public async Task<IReadOnlyList<ConversationSummaryDto>> Handle(GetConversationsQuery request, CancellationToken ct)
    {
        var conversations = await db.Conversations.AsNoTracking().Include(c => c.Participants)
            .Where(c => c.Participants.Any(p => p.UserId == me.Id))
            .ToListAsync(ct);

        var items = await summaries.BuildAsync(conversations, ct);
        // Discussion supprimée : masquée tant qu'aucun nouveau message n'est arrivé
        return items
            .Where(s => s.LastMessage is not null || conversations.First(c => c.Id == s.Conversation.Id).ClearedAtFor(me.Id) is null)
            .OrderByDescending(s => s.LastMessage?.SentAt ?? s.Conversation.CreatedAt).ToList();
    }
}
