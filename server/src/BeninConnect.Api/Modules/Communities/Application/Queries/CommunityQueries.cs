using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Communities.Application;

public sealed record GetCommunitiesQuery(string? Search) : IQuery<IReadOnlyList<CommunityDto>>;

public sealed record GetCommunityQuery(Guid Id) : IQuery<CommunityDto>;

public sealed record GetCommunitiesByIdsQuery(IReadOnlyList<Guid> Ids) : IQuery<IReadOnlyList<CommunityDto>>;

public sealed record GetMemberCommunitiesQuery(Guid UserId) : IQuery<IReadOnlyList<CommunityDto>>;

public sealed record GetCommunityCategoriesQuery : IQuery<IReadOnlyList<string>>;

public sealed record GetCommunityMembersQuery(Guid CommunityId) : IQuery<IReadOnlyList<CommunityMemberDto>>;

public sealed record GetMyJoinRequestsQuery : IQuery<IReadOnlyList<Guid>>;
