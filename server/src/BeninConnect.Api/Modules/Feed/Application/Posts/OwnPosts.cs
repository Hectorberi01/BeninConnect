using BeninConnect.Modules.Feed.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Feed.Domain.Posts;
using BeninConnect.Shared.Application.Common;

namespace BeninConnect.Modules.Feed.Application.Posts;

/// <summary>Publication du membre connecté (403 sinon).</summary>
public sealed class OwnPosts(IFeedDb db, ICurrentUser me)
{
    public async Task<Post> OwnPostAsync(Guid id, string action, CancellationToken ct)
    {
        var post = await db.Posts.Include(p => p.Likes).FirstOrDefaultAsync(p => p.Id == id, ct) ?? throw new NotFoundException("Publication");
        return post.AuthorId == me.Id ? post : throw new ForbiddenException($"Vous ne pouvez {action} que vos propres publications.");
    }
}
