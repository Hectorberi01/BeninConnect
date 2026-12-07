using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Feed.Application;

public sealed class PinCommentHandler(IFeedDb db, OwnPosts ownPosts) : IRequestHandler<PinCommentCommand, PostDto>
{
    public async Task<PostDto> Handle(PinCommentCommand request, CancellationToken ct)
    {
        var post = await ownPosts.OwnPostAsync(request.PostId, "épingler un commentaire de", ct);
        if (request.CommentId is { } id && !await db.Comments.AnyAsync(c => c.Id == id && c.PostId == post.Id, ct))
        {
            throw new NotFoundException("Commentaire");
        }

        post.PinComment(request.CommentId);
        await db.SaveChangesAsync(ct);
        return post.ToDto();
    }
}
