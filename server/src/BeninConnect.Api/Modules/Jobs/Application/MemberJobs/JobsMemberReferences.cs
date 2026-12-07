using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Jobs.Application.Abstractions;
using BeninConnect.Shared.Application.ScheduledTasks;

namespace BeninConnect.Modules.Jobs.Application.MemberJobs;

/// <summary>Membres encore présents dans ce module : mêmes colonnes que celles effacées par DeleteMemberJobData.</summary>
public sealed class JobsMemberReferences(IJobsDb db) : IMemberReferences
{
    public async Task<IReadOnlyCollection<Guid>> MemberIdsAsync(CancellationToken ct) =>
    [
        .. await db.Favorites.Select(f => f.UserId).Distinct().ToListAsync(ct),
        .. await db.Reports.Select(r => r.UserId).Distinct().ToListAsync(ct)
    ];
}
