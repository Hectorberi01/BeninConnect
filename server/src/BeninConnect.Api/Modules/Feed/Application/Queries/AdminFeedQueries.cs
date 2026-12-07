using BeninConnect.Modules.Feed.Contracts;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Feed.Application;

/// <summary>Status : all, visible, hidden, reported.</summary>
public sealed record GetAdminPostsQuery(string? Search, string? Status, Guid? AuthorId, int Skip = 0, int Take = 25) : IQuery<PagedResult<AdminPostDto>>;

public sealed record GetAdminCommentsQuery(Guid PostId) : IQuery<IReadOnlyList<AdminCommentDto>>;
