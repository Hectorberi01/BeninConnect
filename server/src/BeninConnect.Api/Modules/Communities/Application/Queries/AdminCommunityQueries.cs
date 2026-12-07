using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Communities.Application;

public sealed record GetAdminCommunitiesQuery(string? Search) : IQuery<IReadOnlyList<AdminCommunityDto>>;
