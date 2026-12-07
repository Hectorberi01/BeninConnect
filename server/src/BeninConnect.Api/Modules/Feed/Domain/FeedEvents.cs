using BeninConnect.Shared.Domain;
using BeninConnect.Modules.Feed.Domain.Posts;
using BeninConnect.Shared.Domain.DomainEvents;

namespace BeninConnect.Modules.Feed.Domain;

// Faits levés par les publications et les commentaires. Traités au SaveChangesAsync, dans la même transaction :
// les handlers de la couche Application les traduisent en événements d'intégration (notifications, fichiers à effacer).

/// <summary>Membres mentionnés dans une publication (à la création, ou nouveaux à la modification).</summary>
public sealed record MembersMentionedInPost(Post Post, IReadOnlyList<Guid> Mentioned) : IDomainEvent;

/// <summary>Publication aimée par un autre membre que son auteur.</summary>
public sealed record PostLikedBy(Post Post, Guid UserId) : IDomainEvent;

/// <summary>Commentaire ou réponse ajouté ; ParentAuthorId : auteur du commentaire auquel il répond.</summary>
public sealed record CommentAdded(Post Post, Comment Comment, Guid? ParentAuthorId) : IDomainEvent;

/// <summary>Réaction d'un autre membre que l'auteur du commentaire.</summary>
public sealed record CommentReactedBy(Comment Comment, Guid UserId, string Emoji) : IDomainEvent;

/// <summary>Photos ou vidéo qui ne servent plus (remplacées ou publication supprimée).</summary>
public sealed record PostFilesReleased(Post Post, IReadOnlyList<string> Files) : IDomainEvent;
