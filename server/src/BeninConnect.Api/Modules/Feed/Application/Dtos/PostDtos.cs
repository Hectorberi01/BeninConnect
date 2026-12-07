using BeninConnect.Modules.Feed.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using BeninConnect.Modules.Feed.Domain.Posts;
using BeninConnect.Shared.Application.Dtos;

namespace BeninConnect.Modules.Feed.Application.Dtos;

/// <summary>Images : carrousel (ImagePath = la première). MentionIds : membres mentionnés (@Prénom Nom dans le texte).</summary>
public sealed record PostDto(
    Guid Id, Guid AuthorId, Guid? CommunityId, string Content, string? ImagePath, DateTimeOffset CreatedAt,
    PostVisibility Visibility, IReadOnlyList<Guid> LikedBy, int CommentCount, int ShareCount, DateTimeOffset? EditedAt = null,
    string? VideoPath = null, IReadOnlyList<string>? Images = null, IReadOnlyList<Guid>? MentionIds = null,
    DateTimeOffset? PinnedAt = null, Guid? PinnedCommentId = null);

/// <summary>ParentId : réponse à ce commentaire.</summary>
public sealed record CommentDto(
    Guid Id, Guid PostId, Guid AuthorId, string Content, DateTimeOffset CreatedAt, IReadOnlyList<ReactionDto> Reactions,
    Guid? ParentId = null, IReadOnlyList<Guid>? MentionIds = null);

public sealed record SaveStateDto(Guid PostId, bool Saved);
