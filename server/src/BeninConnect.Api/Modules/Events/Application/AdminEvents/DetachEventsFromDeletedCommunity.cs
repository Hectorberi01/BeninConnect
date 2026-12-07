using BeninConnect.Modules.Communities.Contracts;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Communities.Contracts.Events;
using BeninConnect.Modules.Events.Application.CommunityEvents;
using BeninConnect.Shared.Application.IntegrationEvents;

namespace BeninConnect.Modules.Events.Application.AdminEvents;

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
