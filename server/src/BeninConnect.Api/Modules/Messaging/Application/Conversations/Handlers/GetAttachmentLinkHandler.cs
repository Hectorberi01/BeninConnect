using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Messaging.Application;

public sealed class GetAttachmentLinkHandler(IMessagingDb db, ICurrentUser me, IAttachmentLinks links, ConversationStore conversationStore) : IRequestHandler<GetAttachmentLinkQuery, AttachmentLinkDto>
{
    public async Task<AttachmentLinkDto> Handle(GetAttachmentLinkQuery request, CancellationToken ct)
    {
        var message = await db.Messages.AsNoTracking().FirstOrDefaultAsync(m => m.Id == request.MessageId, ct);
        if (message?.Attachment is null)
        {
            throw new NotFoundException("Pièce jointe");
        }

        await conversationStore.LoadMineAsync(message.ConversationId, ct);
        return links.Create(message.Id, me.Id);
    }
}
