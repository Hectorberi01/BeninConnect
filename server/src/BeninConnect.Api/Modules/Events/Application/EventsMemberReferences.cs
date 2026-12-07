using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Events.Application.CommunityEvents;
using BeninConnect.Shared.Application.ScheduledTasks;

namespace BeninConnect.Modules.Events.Application;

/// <summary>Membres encore présents dans ce module : mêmes colonnes que celles effacées par DeleteMemberEvents.</summary>
public sealed class EventsMemberReferences(IEventsDb db) : IMemberReferences
{
    public async Task<IReadOnlyCollection<Guid>> MemberIdsAsync(CancellationToken ct) =>
    [
        .. await db.Events.Select(e => e.OrganizerId).Distinct().ToListAsync(ct),
        .. await db.Events.SelectMany(e => e.Participants).Select(p => p.UserId).Distinct().ToListAsync(ct)
    ];
}
