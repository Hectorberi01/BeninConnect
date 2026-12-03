using BeninConnect.Modules.Communities.Contracts;
using BeninConnect.Modules.Feed.Domain;
using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Feed.Application;

/// <summary>Publication affichée sur la page de partage (hors application) : publique, non masquée, auteur existant. URL d'images absolues.</summary>
public sealed record SharedPostDto(
    Guid Id, string AuthorFirstName, string AuthorLastName, string AuthorCity, string? AuthorAvatarUrl, string Content, string? ImageUrl,
    bool HasVideo, string? Community, DateTimeOffset CreatedAt);

/// <summary>null : introuvable ou non publique.</summary>
public sealed record GetSharedPostQuery(Guid Id) : IQuery<SharedPostDto?>;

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
