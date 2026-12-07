using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Feed.Application;

public sealed class GetFeedHandler(IFeedDb db, PostAccess access) : IRequestHandler<GetFeedQuery, PagedResult<PostDto>>
{
    public async Task<PagedResult<PostDto>> Handle(GetFeedQuery request, CancellationToken ct)
    {
        var take = Math.Clamp(request.Take, 1, 50);
        var skip = Math.Max(0, request.Skip);
        var visible = await access.VisibleAsync(db.Posts.AsNoTracking(), ct);

        var total = await visible.CountAsync(ct);
        var items = await visible.Include(p => p.Likes)
            .OrderByDescending(p => p.CreatedAt).ThenBy(p => p.Id)
            .Skip(skip).Take(take)
            .ToListAsync(ct);

        return new PagedResult<PostDto>(items.Select(p => p.ToDto()).ToList(), total, skip);
    }
}
