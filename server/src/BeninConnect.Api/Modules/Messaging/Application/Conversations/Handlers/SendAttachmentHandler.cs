using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Modules.Messaging.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Media.Contracts.Events;
using BeninConnect.Modules.Messaging.Application.Commands;
using BeninConnect.Modules.Messaging.Application.Dtos;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.IntegrationEvents;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Messaging.Application.Conversations.Handlers;

public sealed class SendAttachmentHandler(IMessagingDb db, IMediaModule media, IEventBus bus, ICurrentUser me, TimeProvider clock, ConversationStore conversationStore, ConversationBroadcaster broadcaster) : IRequestHandler<SendAttachmentCommand, MessageDto>
{
    public async Task<MessageDto> Handle(SendAttachmentCommand request, CancellationToken ct)
    {
        var conversation = await conversationStore.LoadWritableAsync(request.ConversationId, ct);
        var replyTo = await conversationStore.ReplyTargetAsync(conversation, request.ReplyToId, ct);
        var stored = await media.SaveAttachmentAsync(request.Content, request.Length, ct);
        var kind = Enum.Parse<AttachmentKind>(stored.Kind);
        var fallback = kind switch { AttachmentKind.Audio => "Message vocal", AttachmentKind.Image => "Photo", _ => "Document" };
        var attachment = new MessageAttachment(stored.Name, kind, MessageAttachment.CleanFileName(request.FileName, fallback), stored.ContentType,
            stored.Size, kind == AttachmentKind.Audio && request.DurationMs is > 0 ? request.DurationMs : null);

        Message message;
        try
        {
            message = conversation.Post(Guid.NewGuid(), me.Id, request.Caption ?? string.Empty, clock.GetUtcNow(), attachment: attachment, replyTo: replyTo);
            db.Messages.Add(message);
            await broadcaster.NotifyRecipientsAsync(conversation, message, ct);
            await db.SaveChangesAsync(ct);
        }
        catch
        {
            // Message refusé : le fichier déjà enregistré est effacé, hors du lot de la requête (abandonné)
            await bus.PublishNowAsync(new AttachmentsReleased([stored.Name]), CancellationToken.None);
            throw;
        }

        return await broadcaster.BroadcastAsync(conversation, message, ct);
    }
}
