using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Notifications.Application.Notifications;
using BeninConnect.Shared.Application.ScheduledTasks;

namespace BeninConnect.Modules.Notifications.Application;

/// <summary>Membres encore présents dans ce module : mêmes colonnes que celles effacées par DeleteMemberNotifications.</summary>
public sealed class NotificationsMemberReferences(INotificationsDb db) : IMemberReferences
{
    public async Task<IReadOnlyCollection<Guid>> MemberIdsAsync(CancellationToken ct) =>
    [
        .. await db.Notifications.Select(n => n.UserId).Distinct().ToListAsync(ct),
        .. await db.PushDevices.Select(d => d.UserId).Distinct().ToListAsync(ct)
    ];
}
