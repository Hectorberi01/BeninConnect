using BeninConnect.Modules.Notifications.Contracts;
using BeninConnect.Modules.Notifications.Infrastructure.Persistence;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Notifications.Contracts.Dtos;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Dtos;

namespace BeninConnect.Modules.Notifications.Infrastructure;

public sealed class NotificationsModuleService(NotificationsDbContext db) : INotificationsModule, IModuleStatistics
{
    public async Task<IReadOnlyList<MemberDevice>> GetDevicesAsync(Guid userId, CancellationToken ct) =>
        await db.PushDevices.AsNoTracking().Where(d => d.UserId == userId).OrderByDescending(d => d.LastSeenAt)
            .Select(d => new MemberDevice(d.Platform, d.RegisteredAt, d.LastSeenAt)).ToListAsync(ct);

    public async Task<IReadOnlyList<LabelCount>> CountTablesAsync(CancellationToken ct) =>
    [
        new("Notifications", await db.Notifications.CountAsync(ct)),
        new("Téléphones (push)", await db.PushDevices.CountAsync(ct))
    ];
}
