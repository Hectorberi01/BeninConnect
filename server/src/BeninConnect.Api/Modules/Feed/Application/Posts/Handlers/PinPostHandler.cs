using BeninConnect.Modules.Feed.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Feed.Application.Commands;
using BeninConnect.Modules.Feed.Application.Dtos;
using BeninConnect.Modules.Feed.Domain.Posts;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Feed.Application.Posts.Handlers;

public sealed class PinPostHandler(IFeedDb db, ICurrentUser me, TimeProvider clock, OwnPosts ownPosts) : IRequestHandler<PinPostCommand, PostDto>
{
    public async Task<PostDto> Handle(PinPostCommand request, CancellationToken ct)
    {
        var post = await ownPosts.OwnPostAsync(request.PostId, "épingler", ct);
        if (request.Pinned && post.PinnedAt is null
            && await db.Posts.CountAsync(p => p.AuthorId == me.Id && p.PinnedAt != null, ct) >= Post.MaxPinned)
        {
            throw new DomainException($"Vous pouvez épingler au plus {Post.MaxPinned} publications : désépinglez-en une d'abord.");
        }

        if (request.Pinned)
        {
            post.Pin(clock.GetUtcNow());
        }
        else
        {
            post.Unpin();
        }

        await db.SaveChangesAsync(ct);
        return post.ToDto();
    }
}
