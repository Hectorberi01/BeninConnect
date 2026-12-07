using BeninConnect.Modules.Feed.Contracts;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Feed.Application.Dtos;
using BeninConnect.Modules.Feed.Contracts.Dtos;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Feed.Application.Queries;

/// <summary>Status : all, visible, hidden, reported.</summary>
public sealed record GetAdminPostsQuery(string? Search, string? Status, Guid? AuthorId, int Skip = 0, int Take = 25) : IQuery<PagedResult<AdminPostDto>>;

public sealed record GetAdminCommentsQuery(Guid PostId) : IQuery<IReadOnlyList<AdminCommentDto>>;
