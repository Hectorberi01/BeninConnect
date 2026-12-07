using BeninConnect.Modules.Feed.Contracts;
using BeninConnect.Modules.Feed.Domain;
using BeninConnect.Modules.Moderation.Contracts;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Feed.Application.Posts;
using BeninConnect.Modules.Feed.Application.Queries;
using BeninConnect.Modules.Feed.Contracts.Dtos;
using BeninConnect.Modules.Feed.Domain.Posts;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Feed.Application.AdminFeed.Handlers;

public sealed class GetAdminPostsHandler(IFeedDb db, AdminPostReader reader, IModerationModule moderation) : IRequestHandler<GetAdminPostsQuery, PagedResult<AdminPostDto>>
{
    public async Task<PagedResult<AdminPostDto>> Handle(GetAdminPostsQuery request, CancellationToken ct)
    {
        var (skip, take) = Text.Page(request.Skip, request.Take);
        var posts = db.Posts.AsNoTracking();
        if (Text.Like(request.Search) is { } q)
        {
            posts = posts.Where(p => p.Content.ToLower().Contains(q));
        }

        if (request.AuthorId is { } author)
        {
            posts = posts.Where(p => p.AuthorId == author);
        }

        if (request.Status == "reported")
        {
            var reported = await moderation.GetOpenTargetIdsAsync(ReportTarget.Post, ct);
            posts = posts.Where(p => reported.Contains(p.Id));
        }

        posts = request.Status switch
        {
            "visible" => posts.Where(p => !p.IsHidden),
            "hidden" => posts.Where(p => p.IsHidden),
            _ => posts
        };

        var total = await posts.CountAsync(ct);
        var page = await posts.Include(p => p.Likes).OrderByDescending(p => p.CreatedAt).Skip(skip).Take(take).ToListAsync(ct);
        return new PagedResult<AdminPostDto>(await reader.DescribeAsync(page, ct), total, skip);
    }
}
