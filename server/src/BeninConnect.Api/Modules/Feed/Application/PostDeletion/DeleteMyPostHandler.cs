using BeninConnect.Modules.Feed.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Feed.Application.Commands;
using BeninConnect.Modules.Feed.Application.Posts;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Feed.Application.PostDeletion;

public sealed class DeleteMyPostHandler(IFeedDb db, ICurrentUser me) : IRequestHandler<DeleteMyPostCommand, bool>
{
    public async Task<bool> Handle(DeleteMyPostCommand request, CancellationToken ct)
    {
        var post = await db.Posts.FirstOrDefaultAsync(p => p.Id == request.Id, ct) ?? throw new NotFoundException("Publication");
        if (post.AuthorId != me.Id)
        {
            throw new ForbiddenException("Vous ne pouvez supprimer que vos propres publications.");
        }

        post.Delete(); // PostFilesReleased : photos et vidéo effacées avec elle
        db.Posts.Remove(post);
        await db.SaveChangesAsync(ct);
        return true;
    }
}
