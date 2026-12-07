using BeninConnect.Modules.Feed.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Feed.Application;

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
