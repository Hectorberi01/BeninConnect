namespace BeninConnect.Modules.Feed.Contracts.Dtos;

/// <summary>Publication vue par la console (noms résolus via Identity et Communities).</summary>
public sealed record AdminPostDto(
    Guid Id, Guid AuthorId, string AuthorName, Guid? CommunityId, string? CommunityName, string Content, string? ImagePath,
    DateTimeOffset CreatedAt, string Visibility, int LikeCount, int CommentCount, bool IsHidden, string? HiddenReason, int ReportCount);

/// <summary>Publication ou commentaire : aperçu pour la modération (PostId = publication parente).</summary>
public sealed record ContentPreview(Guid Id, string Content, Guid AuthorId, Guid PostId);

public sealed record FeedStats(int Posts, int HiddenPosts, int Comments, IReadOnlyList<DateTimeOffset> PostedSince);
