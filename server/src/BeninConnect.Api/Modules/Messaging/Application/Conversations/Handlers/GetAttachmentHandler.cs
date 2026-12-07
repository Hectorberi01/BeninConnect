using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Messaging.Application.Dtos;
using BeninConnect.Modules.Messaging.Application.Queries;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Messaging.Application.Conversations.Handlers;

public sealed class GetAttachmentHandler(IMessagingDb db, IMediaModule media, IAttachmentLinks links, ICurrentUser me, ConversationStore conversationStore) : IRequestHandler<GetAttachmentQuery, AttachmentDownload>
{
    public async Task<AttachmentDownload> Handle(GetAttachmentQuery request, CancellationToken ct)
    {
        // Jeton du membre, sinon lien signé valide (401 dans les autres cas)
        var userId = (request.Signature is null
                         ? me.IsAuthenticated ? me.Id : (Guid?)null
                         : links.Verify(request.MessageId, request.UserId, request.Expires, request.Signature))
                     ?? throw new UnauthorizedAccessException("Lien expiré ou invalide.");
        var message = await db.Messages.AsNoTracking().FirstOrDefaultAsync(m => m.Id == request.MessageId, ct);
        if (message?.Attachment is not { } attachment)
        {
            throw new NotFoundException("Pièce jointe");
        }

        await conversationStore.LoadForAsync(message.ConversationId, userId, ct); // participants uniquement (404 sinon)
        var file = await media.OpenAttachmentAsync(attachment.Name, ct) ?? throw new NotFoundException("Pièce jointe");
        return new AttachmentDownload(file.Content, file.Length, file.ContentType, attachment.FileName);
    }
}
