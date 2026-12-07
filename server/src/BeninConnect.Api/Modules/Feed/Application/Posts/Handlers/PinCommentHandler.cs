using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Feed.Application.Commands;
using BeninConnect.Modules.Feed.Application.Dtos;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Feed.Application.Posts.Handlers;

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
