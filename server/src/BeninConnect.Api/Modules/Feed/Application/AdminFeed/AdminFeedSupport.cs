using BeninConnect.Modules.Feed.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Feed.Application;

/// <summary>Outils communs aux handlers de ce cas d'usage.</summary>
public sealed class AdminFeedSupport(IFeedDb db)
{
    public async Task<Post> LoadAsync(Guid id, CancellationToken ct) =>
        await db.Posts.Include(p => p.Likes).FirstOrDefaultAsync(p => p.Id == id, ct) ?? throw new NotFoundException("Publication");
}
