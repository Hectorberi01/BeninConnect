using BeninConnect.Modules.Communities.Contracts;
using BeninConnect.Modules.Feed.Domain;
using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Feed.Application.Dtos;
using BeninConnect.Modules.Feed.Application.Posts;
using BeninConnect.Modules.Feed.Application.Queries;
using BeninConnect.Modules.Feed.Domain.Posts;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Feed.Application;

public sealed class GetSharedPostHandler(IFeedDb db, IMemberDirectory memberDirectory, ICommunityDirectory communityDirectory, IMediaModule media)
    : IRequestHandler<GetSharedPostQuery, SharedPostDto?>
{
    public async Task<SharedPostDto?> Handle(GetSharedPostQuery request, CancellationToken ct)
    {
        var post = await db.Posts.AsNoTracking().Where(Post.IsPubliclyVisible).FirstOrDefaultAsync(p => p.Id == request.Id, ct);
        if (post is null || (await memberDirectory.GetUsersForViewerAsync(null, [post.AuthorId], ct)).GetValueOrDefault(post.AuthorId) is not { } author)
        {
            return null;
        }

        var community = post.CommunityId is { } cid ? (await communityDirectory.GetInfosAsync([cid], ct)).GetValueOrDefault(cid)?.Name : null;
        return new SharedPostDto(post.Id, author.FirstName, author.LastName, author.City, media.ImageUrl(author.AvatarImage), post.Content, media.ImageUrl(post.ImagePath),
            post.VideoPath is not null, community, post.CreatedAt);
    }
}
