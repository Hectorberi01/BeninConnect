using BeninConnect.Shared.Application;
using BeninConnect.Modules.Communities.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Communities.Application.Queries;

public sealed record GetAdminCommunitiesQuery(string? Search) : IQuery<IReadOnlyList<AdminCommunityDto>>;
