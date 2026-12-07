using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Communities.Application.Dtos;
using BeninConnect.Modules.Communities.Application.Queries;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Communities.Application.Communities.Handlers;

public sealed class GetCommunitiesByIdsHandler(CommunitySupport support) : IRequestHandler<GetCommunitiesByIdsQuery, IReadOnlyList<CommunityDto>>
{
    public async Task<IReadOnlyList<CommunityDto>> Handle(GetCommunitiesByIdsQuery request, CancellationToken ct)
    {
        var ids = request.Ids.Distinct().Take(500).ToList();
        return (await support.Read.Where(c => ids.Contains(c.Id)).ToListAsync(ct)).Select(c => c.ToDto()).ToList();
    }
}
