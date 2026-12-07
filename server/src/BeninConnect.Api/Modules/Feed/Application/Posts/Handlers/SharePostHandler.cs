using BeninConnect.Shared.Application;
using BeninConnect.Modules.Feed.Application.Commands;
using BeninConnect.Modules.Feed.Application.Dtos;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Feed.Application.Posts.Handlers;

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
