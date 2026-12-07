using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Feed.Application;

public sealed class SharePostHandler(IFeedDb db, PostAccess access) : IRequestHandler<SharePostCommand, PostDto>
{
    public async Task<PostDto> Handle(SharePostCommand request, CancellationToken ct)
    {
        var post = await access.GetVisibleAsync(request.PostId, ct);
        post.Share();
        await db.AdjustCountersAsync(post.Id, 0, 1, ct);
        return post.ToDto();
    }
}
