using BeninConnect.Modules.Communities.Contracts;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Feed.Application;

/// <summary>Communauté supprimée : ses publications restent, hors communauté.</summary>
public sealed class DetachPostsFromDeletedCommunity(IFeedDb db) : IIntegrationEventHandler<CommunityDeleted>
{
    public async Task Handle(CommunityDeleted e, CancellationToken ct)
    {
        foreach (var post in await db.Posts.Where(p => p.CommunityId == e.CommunityId).ToListAsync(ct))
        {
            post.DetachFromCommunity();
        }

        await db.SaveChangesAsync(ct);
    }
}
