using BeninConnect.Shared.Application;
using BeninConnect.Shared.Application.IntegrationEvents;

namespace BeninConnect.Modules.Feed.Contracts.Events;

/// <summary>Publication du compte officiel : tous les membres sont prévenus.</summary>
public sealed record OfficialPostPublished(Guid PostId, Guid AuthorId, string Excerpt) : IIntegrationEvent;

public sealed record PostLiked(Guid PostId, Guid PostAuthorId, Guid ActorId, string Excerpt) : IIntegrationEvent;

public sealed record PostCommented(Guid PostId, Guid PostAuthorId, Guid ActorId, string CommentExcerpt) : IIntegrationEvent;

/// <summary>Réponse à un commentaire : l'auteur du commentaire d'origine est prévenu.</summary>
public sealed record CommentReplied(Guid PostId, Guid ParentAuthorId, Guid ActorId, string Excerpt) : IIntegrationEvent;

/// <summary>Membres mentionnés (@) dans une publication ou un commentaire.</summary>
public sealed record MembersMentioned(Guid PostId, Guid ActorId, IReadOnlyList<Guid> UserIds, string Excerpt, bool InComment) : IIntegrationEvent;

public sealed record CommentReacted(Guid PostId, Guid CommentAuthorId, Guid ActorId, string Emoji, string CommentExcerpt) : IIntegrationEvent;
