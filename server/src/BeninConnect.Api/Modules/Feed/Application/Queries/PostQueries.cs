using BeninConnect.Shared.Application;
using BeninConnect.Modules.Feed.Application.Dtos;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Feed.Application.Queries;

public sealed record GetFeedQuery(int Skip, int Take) : IQuery<PagedResult<PostDto>>;

public sealed record GetPostQuery(Guid Id) : IQuery<PostDto>;

/// <summary>Tag : publications portant ce hashtag (sans #). Avec AuthorId : les publications épinglées d'abord.</summary>
public sealed record GetPostsQuery(Guid? AuthorId, Guid? CommunityId, string? Search, string? Tag = null) : IQuery<IReadOnlyList<PostDto>>;

/// <summary>Publications enregistrées, de la plus récemment enregistrée à la plus ancienne.</summary>
public sealed record GetSavedPostsQuery : IQuery<IReadOnlyList<PostDto>>;

public sealed record GetSavedPostIdsQuery : IQuery<IReadOnlyList<Guid>>;

public sealed record GetCommentsQuery(Guid PostId) : IQuery<IReadOnlyList<CommentDto>>;
