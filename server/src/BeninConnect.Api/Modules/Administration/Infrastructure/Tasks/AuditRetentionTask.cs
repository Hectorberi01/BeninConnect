using BeninConnect.Modules.Administration.Application;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Administration.Application.AdminSessions;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.ScheduledTasks;

namespace BeninConnect.Modules.Administration.Infrastructure.Tasks;

/// <summary>Journal d'audit : entrées plus anciennes que Audit:RetentionMonths (12 par défaut) supprimées.</summary>
public sealed class AuditRetentionTask(IAdministrationDb db, AuditSettings settings, TimeProvider clock) : IScheduledTask
{
    public bool Enabled => settings.RetentionMonths > 0;

    public async Task<string> RunAsync(ScheduledTaskRun run, CancellationToken ct)
    {
        var limit = clock.GetUtcNow().AddMonths(-settings.RetentionMonths);
        var deleted = await db.AuditEntries.Where(e => e.At < limit).ExecuteDeleteAsync(ct);
        return $"{deleted} entrée(s) de plus de {settings.RetentionMonths} mois supprimée(s).";
    }
}
