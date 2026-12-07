using BeninConnect.Modules.Events.Domain;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Events.Application;

/// <summary>Outils partagés par les handlers des événements.</summary>
public sealed class EventSupport(IEventsDb db, TimeProvider clock)
{
    public IQueryable<CommunityEvent> Upcoming
    {
        get
        {
            var now = clock.GetUtcNow();
            return db.Events.AsNoTracking().Include(e => e.Participants).Where(e => e.EndsAt >= now);
        }
    }
}
