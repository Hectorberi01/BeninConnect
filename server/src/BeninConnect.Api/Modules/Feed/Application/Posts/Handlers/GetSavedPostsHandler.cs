using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Feed.Application.Dtos;
using BeninConnect.Modules.Feed.Application.Queries;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Feed.Application.Posts.Handlers;

public sealed class GetSavedPostsHandler(IFeedDb db, PostAccess access, ICurrentUser me) : IRequestHandler<GetSavedPostsQuery, IReadOnlyList<PostDto>>
{
    public async Task<IReadOnlyList<PostDto>> Handle(GetSavedPostsQuery request, CancellationToken ct)
    {
        var saved = await db.SavedPosts.AsNoTracking().Where(s => s.UserId == me.Id).OrderByDescending(s => s.SavedAt)
            .Select(s => s.PostId).Take(200).ToListAsync(ct);
        var visible = await (await access.VisibleAsync(db.Posts.AsNoTracking().Include(p => p.Likes), ct))
            .Where(p => saved.Contains(p.Id)).ToDictionaryAsync(p => p.Id, ct);
        return saved.Where(visible.ContainsKey).Select(id => visible[id].ToDto()).ToList();
    }
}
