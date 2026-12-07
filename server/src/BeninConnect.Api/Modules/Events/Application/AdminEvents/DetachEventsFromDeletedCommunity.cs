using BeninConnect.Modules.Communities.Contracts;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Events.Application;

public sealed class DetachEventsFromDeletedCommunity(IEventsDb db) : IIntegrationEventHandler<CommunityDeleted>
{
    public async Task Handle(CommunityDeleted e, CancellationToken ct)
    {
        foreach (var ev in await db.Events.Where(x => x.CommunityId == e.CommunityId).ToListAsync(ct))
        {
            ev.DetachFromCommunity();
        }

        await db.SaveChangesAsync(ct);
    }
}
