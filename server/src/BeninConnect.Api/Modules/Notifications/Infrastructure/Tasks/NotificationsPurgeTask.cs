using BeninConnect.Modules.Notifications.Application;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Notifications.Application.Notifications;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.ScheduledTasks;

namespace BeninConnect.Modules.Notifications.Infrastructure.Tasks;

/// <summary>Purge : notifications lues anciennes, toutes les notifications très anciennes, appareils push inactifs.</summary>
public sealed class NotificationsPurgeTask(INotificationsDb db, NotificationRetention retention, TimeProvider clock) : IScheduledTask
{
    public bool Enabled => true;

    public async Task<string> RunAsync(ScheduledTaskRun run, CancellationToken ct)
    {
        var now = clock.GetUtcNow();
        var readLimit = now.AddDays(-Math.Max(1, retention.ReadDays));
        var allLimit = now.AddDays(-Math.Max(retention.ReadDays, retention.AllDays));
        var deviceLimit = now.AddDays(-Math.Max(1, retention.DeviceDays));

        var notifications = await db.Notifications
            .Where(n => n.CreatedAt < allLimit || (n.IsRead && n.CreatedAt < readLimit))
            .ExecuteDeleteAsync(ct);
        var devices = await db.PushDevices.Where(d => d.LastSeenAt < deviceLimit).ExecuteDeleteAsync(ct);
        return $"{notifications} notification(s) et {devices} appareil(s) inactif(s) supprimé(s).";
    }
}
