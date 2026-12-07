using BeninConnect.Modules.Feed.Domain;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Feed.Application;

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
