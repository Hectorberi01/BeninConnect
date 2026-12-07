namespace BeninConnect.Modules.Feed.Application.Dtos;

public sealed record AdminCommentDto(Guid Id, Guid PostId, Guid AuthorId, string AuthorName, string Content, DateTimeOffset CreatedAt);
