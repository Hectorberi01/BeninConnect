using BeninConnect.Modules.Messaging.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using BeninConnect.Modules.Messaging.Application.Dtos;
using BeninConnect.Shared.Application.Common;

namespace BeninConnect.Modules.Messaging.Application.Conversations;

public static class MessagingMapping
{
    public static List<Guid> ParticipantIds(this Conversation c) => c.Participants.Select(p => p.UserId).ToList();

    public static ConversationDto ToDto(this Conversation c) =>
        new(c.Id, c.Participants.Select(p => p.UserId).ToList(), c.CreatedAt);

    /// <summary>Nécessite l'inclusion de Reactions. replyTo : message cité (sinon pas de citation).</summary>
    public static MessageDto ToDto(this Message m, Message? replyTo = null) =>
        new(m.Id, m.ConversationId, m.SenderId, m.Content, m.SentAt, m.IsRead, m.IsSimulated, m.Reactions.ToDto(), m.EditedAt, m.IsDeleted,
            m.Attachment is { } a ? new AttachmentDto(a.Kind, a.FileName, a.ContentType, a.Size, a.DurationMs) : null, m.SharedPostId,
            replyTo is null ? null : new ReplyDto(replyTo.Id, replyTo.SenderId, replyTo.IsDeleted ? string.Empty : Text.Excerpt(replyTo.Preview(), 120),
                replyTo.IsDeleted, replyTo.Attachment?.Kind));

    /// <summary>Aperçu (notification, liste des conversations) : texte ou type de pièce jointe.</summary>
    public static string Preview(this Message m) => m.Attachment switch
    {
        { Kind: AttachmentKind.Image } => string.IsNullOrEmpty(m.Content) ? "📷 Photo" : $"📷 {m.Content}",
        { Kind: AttachmentKind.Audio } => "🎤 Message vocal",
        { } file => $"📄 {file.FileName}",
        null when m.SharedPostId is not null => string.IsNullOrEmpty(m.Content) ? "📰 Publication partagée" : $"📰 {m.Content}",
        null => m.Content,
    };
}
