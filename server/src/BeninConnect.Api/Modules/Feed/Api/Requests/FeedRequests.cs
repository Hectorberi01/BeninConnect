using BeninConnect.Modules.Feed.Domain;
using BeninConnect.Modules.Feed.Domain.Posts;

namespace BeninConnect.Modules.Feed.Api.Requests;

public sealed record UpdatePostRequest(
    string Content, string? ImagePath, PostVisibility Visibility, string? VideoPath = null,
    IReadOnlyList<string>? Images = null, IReadOnlyList<Guid>? Mentions = null);

public sealed record CommentRequest(string Content, Guid? ParentId = null, IReadOnlyList<Guid>? Mentions = null);

public sealed record PinCommentRequest(Guid? CommentId);
