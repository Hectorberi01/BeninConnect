using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Voyages.Application.Abstractions;
using BeninConnect.Shared.Application.ScheduledTasks;

namespace BeninConnect.Modules.Voyages.Application.Background;

/// <summary>Membres encore présents dans ce module : mêmes colonnes que celles effacées par DeleteMemberVoyages.</summary>
public sealed class VoyagesMemberReferences(IVoyagesDb db) : IMemberReferences
{
    public async Task<IReadOnlyCollection<Guid>> MemberIdsAsync(CancellationToken ct) =>
    [
        .. await db.Trips.Select(t => t.TravelerId).Distinct().ToListAsync(ct),
        .. await db.Bookings.Select(b => b.SenderId).Distinct().ToListAsync(ct),
        .. await db.Reviews.Select(r => r.AuthorId).Distinct().ToListAsync(ct),
        .. await db.Reviews.Select(r => r.TargetId).Distinct().ToListAsync(ct),
        .. await db.Reports.Select(r => r.AuthorId).Distinct().ToListAsync(ct),
        .. await db.Alerts.Select(a => a.UserId).Distinct().ToListAsync(ct)
    ];
}
