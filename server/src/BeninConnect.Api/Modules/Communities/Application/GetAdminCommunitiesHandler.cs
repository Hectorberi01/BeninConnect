using BeninConnect.Modules.Feed.Contracts;
using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Communities.Application.Communities;
using BeninConnect.Modules.Communities.Application.Dtos;
using BeninConnect.Modules.Communities.Application.Queries;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Communities.Application;

public sealed class GetAdminCommunitiesHandler(ICommunitiesDb db, IMemberDirectory memberDirectory, IFeedStatistics feedStatistics) : IRequestHandler<GetAdminCommunitiesQuery, IReadOnlyList<AdminCommunityDto>>
{
    public async Task<IReadOnlyList<AdminCommunityDto>> Handle(GetAdminCommunitiesQuery request, CancellationToken ct)
    {
        var communities = db.Communities.AsNoTracking();
        if (Text.Like(request.Search) is { } q)
        {
            communities = communities.Where(c => c.Name.ToLower().Contains(q) || c.City.ToLower().Contains(q));
        }

        var list = await communities.OrderBy(c => c.Name)
            .Select(c => new { c.Id, c.Name, c.Category, c.City, c.Country, c.Visibility, c.OwnerId, Members = c.Members.Count, Requests = c.JoinRequests.Count, c.CreatedAt })
            .ToListAsync(ct);
        var owners = await memberDirectory.GetNamesAsync(list.Select(c => c.OwnerId), ct);
        var posts = await feedStatistics.CountPostsByCommunityAsync(ct);
        return list.Select(c => new AdminCommunityDto(c.Id, c.Name, c.Category, c.City, c.Country, c.Visibility,
            owners.GetValueOrDefault(c.OwnerId) ?? "—", c.Members, posts.GetValueOrDefault(c.Id), c.Requests, c.CreatedAt)).ToList();
    }
}
