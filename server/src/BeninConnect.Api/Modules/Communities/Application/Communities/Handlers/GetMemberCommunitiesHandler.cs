using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Communities.Application.Dtos;
using BeninConnect.Modules.Communities.Application.Queries;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Communities.Application.Communities.Handlers;

public sealed class GetMemberCommunitiesHandler(CommunitySupport support) : IRequestHandler<GetMemberCommunitiesQuery, IReadOnlyList<CommunityDto>>
{
    public async Task<IReadOnlyList<CommunityDto>> Handle(GetMemberCommunitiesQuery request, CancellationToken ct) =>
        (await support.Read.Where(c => c.Members.Any(m => m.UserId == request.UserId)).OrderBy(c => c.Name).ToListAsync(ct))
        .Select(c => c.ToDto()).ToList();
}
