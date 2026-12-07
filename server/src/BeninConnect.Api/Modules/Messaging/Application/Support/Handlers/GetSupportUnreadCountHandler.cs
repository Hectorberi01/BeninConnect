using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Messaging.Application.Conversations;
using BeninConnect.Modules.Messaging.Application.Queries;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Messaging.Application.Support.Handlers;

public sealed class GetSupportUnreadCountHandler(IMessagingDb db, IOfficialAccount officialAccount) : IRequestHandler<GetSupportUnreadCountQuery, CountDto>
{
    public async Task<CountDto> Handle(GetSupportUnreadCountQuery request, CancellationToken ct)
    {
        var official = await officialAccount.GetOfficialAccountAsync(ct);
        var support = db.Conversations.Where(c => c.Participants.Any(p => p.UserId == official)).Select(c => c.Id);
        return new CountDto(await db.Messages.CountAsync(m => support.Contains(m.ConversationId) && m.SenderId != official && !m.IsRead, ct));
    }
}
