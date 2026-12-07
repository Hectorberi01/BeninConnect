using BeninConnect.Modules.Feed.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Feed.Application.Commands;
using BeninConnect.Modules.Feed.Application.Dtos;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Feed.Application.Posts.Handlers;

public sealed class ReactToCommentHandler(IFeedDb db, PostAccess access, ICurrentUser me, TimeProvider clock) : IRequestHandler<ReactToCommentCommand, CommentDto>
{
    public async Task<CommentDto> Handle(ReactToCommentCommand request, CancellationToken ct)
    {
        await access.GetVisibleAsync(request.PostId, ct);
        var comment = await db.Comments.Include(c => c.Reactions)
                          .FirstOrDefaultAsync(c => c.Id == request.CommentId && c.PostId == request.PostId, ct)
                      ?? throw new NotFoundException("Commentaire");

        comment.React(me.Id, request.Emoji, clock.GetUtcNow()); // CommentReactedBy : l'auteur du commentaire est prévenu
        await db.SaveChangesAsync(ct);

        return comment.ToDto();
    }
}
