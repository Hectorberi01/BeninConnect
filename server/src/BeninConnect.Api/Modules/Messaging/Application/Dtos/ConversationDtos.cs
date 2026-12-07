using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Messaging.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using BeninConnect.Modules.Identity.Contracts.Dtos;
using BeninConnect.Modules.Messaging.Application.Conversations;
using BeninConnect.Shared.Application.Dtos;

namespace BeninConnect.Modules.Messaging.Application.Dtos;

public sealed record ConversationDto(Guid Id, IReadOnlyList<Guid> ParticipantIds, DateTimeOffset CreatedAt);

public sealed record AttachmentDto(AttachmentKind Kind, string FileName, string ContentType, long Size, int? DurationMs);

public sealed record MessageDto(
    Guid Id, Guid ConversationId, Guid SenderId, string Content, DateTimeOffset SentAt, bool IsRead, bool IsSimulated,
    IReadOnlyList<ReactionDto> Reactions, DateTimeOffset? EditedAt = null, bool IsDeleted = false, AttachmentDto? Attachment = null,
    Guid? SharedPostId = null, ReplyDto? ReplyTo = null);

/// <summary>Message cité par une réponse : extrait du texte ou type de pièce jointe.</summary>
public sealed record ReplyDto(Guid Id, Guid SenderId, string Excerpt, bool IsDeleted, AttachmentKind? Kind);

/// <summary>Fichier d'une pièce jointe, après contrôle d'accès.</summary>
public sealed record AttachmentDownload(Stream Content, long? Length, string ContentType, string FileName);

/// <summary>IsBlocked : l'un des deux a bloqué l'autre. OtherOnline / OtherLastSeenAt : présence de l'autre participant.</summary>
public sealed record ConversationSummaryDto(
    ConversationDto Conversation, UserDto OtherParticipant, MessageDto? LastMessage, int UnreadCount, bool IsBlocked = false,
    bool OtherOnline = false, DateTimeOffset? OtherLastSeenAt = null);

public sealed record AttachmentLinkDto(string Url, DateTimeOffset ExpiresAt);
