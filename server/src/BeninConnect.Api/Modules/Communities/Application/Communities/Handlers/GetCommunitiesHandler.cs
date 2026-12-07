using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Communities.Application.Dtos;
using BeninConnect.Modules.Communities.Application.Queries;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Communities.Application.Communities.Handlers;

public sealed class GetCommunitiesHandler(CommunitySupport support) : IRequestHandler<GetCommunitiesQuery, IReadOnlyList<CommunityDto>>
{
    public async Task<IReadOnlyList<CommunityDto>> Handle(GetCommunitiesQuery request, CancellationToken ct)
    {
        var query = support.Read;
        if (!string.IsNullOrWhiteSpace(request.Search))
        {
            var q = request.Search.Trim().ToLower();
            query = query.Where(c => c.Name.ToLower().Contains(q) || c.Description.ToLower().Contains(q)
                                     || c.City.ToLower().Contains(q) || c.Country.ToLower().Contains(q) || c.Category.ToLower().Contains(q));
        }

        var list = await query.ToListAsync(ct);
        return list.OrderByDescending(c => c.Members.Count).Select(c => c.ToDto()).ToList();
    }
}
