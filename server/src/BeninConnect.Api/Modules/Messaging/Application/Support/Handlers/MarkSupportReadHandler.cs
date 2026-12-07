using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Messaging.Application;

public sealed class MarkSupportReadHandler(IMessagingDb db, IChatNotifier live, SupportConversations supportConversations, OfficialMessages officialMessages) : IRequestHandler<MarkSupportReadCommand, CountDto>
{
    public async Task<CountDto> Handle(MarkSupportReadCommand request, CancellationToken ct)
    {
        var (conversation, official) = await supportConversations.LoadAsync(request.ConversationId, ct);
        var count = await officialMessages.MarkReadAsync(conversation.Id, official, ct);
        await db.SaveChangesAsync(ct);
        if (count > 0)
        {
            await live.ConversationReadAsync([SupportConversations.Member(conversation, official)], conversation.Id, official, ct);
        }

        return new CountDto(count);
    }
}
