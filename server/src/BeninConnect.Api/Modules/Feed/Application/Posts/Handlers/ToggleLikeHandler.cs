using BeninConnect.Modules.Feed.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Feed.Application.Commands;
using BeninConnect.Modules.Feed.Application.Dtos;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Feed.Application.Posts.Handlers;

public sealed class ToggleLikeHandler(IFeedDb db, PostAccess access, ICurrentUser me, TimeProvider clock) : IRequestHandler<ToggleLikeCommand, PostDto>
{
    public async Task<PostDto> Handle(ToggleLikeCommand request, CancellationToken ct)
    {
        var post = await access.GetVisibleAsync(request.PostId, ct);
        post.ToggleLike(me.Id, clock.GetUtcNow()); // PostLikedBy : l'auteur est prévenu
        await db.SaveChangesAsync(ct);

        return post.ToDto();
    }
}
