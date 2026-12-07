using BeninConnect.Shared.Application;
using BeninConnect.Modules.Messaging.Application.Dtos;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Messaging.Application.Queries;

public sealed record GetConversationsQuery : IQuery<IReadOnlyList<ConversationSummaryDto>>;

public sealed record GetConversationQuery(Guid Id) : IQuery<ConversationSummaryDto>;

public sealed record GetMessagesQuery(Guid ConversationId) : IQuery<IReadOnlyList<MessageDto>>;

/// <summary>Téléchargement réservé aux participants : jeton du membre, ou lien signé (UserId, Expires, Signature) créé par GetAttachmentLinkQuery.</summary>
public sealed record GetAttachmentQuery(Guid MessageId, Guid? UserId = null, long? Expires = null, string? Signature = null) : IQuery<AttachmentDownload>;

/// <summary>Lien signé de courte durée vers une pièce jointe (image, audio, PDF ouverts sans en-tête).</summary>
public sealed record GetAttachmentLinkQuery(Guid MessageId) : IQuery<AttachmentLinkDto>;

public sealed record GetUnreadMessageCountQuery : IQuery<CountDto>;
