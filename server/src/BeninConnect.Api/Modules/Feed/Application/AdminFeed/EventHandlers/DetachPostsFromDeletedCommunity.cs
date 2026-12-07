using BeninConnect.Modules.Communities.Contracts;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Communities.Contracts.Events;
using BeninConnect.Modules.Feed.Application.Posts;
using BeninConnect.Shared.Application.IntegrationEvents;

namespace BeninConnect.Modules.Feed.Application.AdminFeed.EventHandlers;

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
