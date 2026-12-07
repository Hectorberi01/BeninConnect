using BeninConnect.Modules.Feed.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Feed.Application.Dtos;
using BeninConnect.Modules.Feed.Application.Queries;
using BeninConnect.Modules.Feed.Domain.Posts;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Feed.Application.Posts.Handlers;

public sealed class GetPostsHandler(IFeedDb db, PostAccess access) : IRequestHandler<GetPostsQuery, IReadOnlyList<PostDto>>
{
    public async Task<IReadOnlyList<PostDto>> Handle(GetPostsQuery request, CancellationToken ct)
    {
        var query = await access.VisibleAsync(db.Posts.AsNoTracking().Include(p => p.Likes), ct);
        if (request.AuthorId is { } author)
        {
            query = query.Where(p => p.AuthorId == author);
        }

        if (request.CommunityId is { } community)
        {
            query = query.Where(p => p.CommunityId == community);
        }

        if (!string.IsNullOrWhiteSpace(request.Search))
        {
            var q = request.Search.Trim().ToLower();
            query = query.Where(p => p.Content.ToLower().Contains(q));
        }

        if (!string.IsNullOrWhiteSpace(request.Tag))
        {
            var tag = SocialText.NormalizeTag(request.Tag);
            query = query.Where(p => p.Tags.Contains(tag));
        }

        var limit = string.IsNullOrWhiteSpace(request.Search) ? 200 : 30;
        var ordered = request.AuthorId is not null
            ? query.OrderByDescending(p => p.PinnedAt != null).ThenByDescending(p => p.PinnedAt).ThenByDescending(p => p.CreatedAt)
            : query.OrderByDescending(p => p.CreatedAt);
        return (await ordered.Take(limit).ToListAsync(ct)).Select(p => p.ToDto()).ToList();
    }
}
