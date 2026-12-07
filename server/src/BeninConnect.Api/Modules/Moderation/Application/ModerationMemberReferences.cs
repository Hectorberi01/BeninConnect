using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Shared.Application.ScheduledTasks;

namespace BeninConnect.Modules.Moderation.Application;

/// <summary>Membres encore présents dans ce module : mêmes colonnes que celles effacées par DeleteMemberReports.</summary>
public sealed class ModerationMemberReferences(IModerationDb db) : IMemberReferences
{
    public async Task<IReadOnlyCollection<Guid>> MemberIdsAsync(CancellationToken ct) =>
    [
        .. await db.Reports.Select(r => r.ReporterId).Distinct().ToListAsync(ct)
    ];
}
