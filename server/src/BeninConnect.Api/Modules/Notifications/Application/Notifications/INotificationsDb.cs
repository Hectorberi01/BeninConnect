using BeninConnect.Modules.Notifications.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Notifications.Domain.Notifications;

namespace BeninConnect.Modules.Notifications.Application.Notifications;

public interface INotificationsDb : IModuleDb
{
    DbSet<Notification> Notifications { get; }
    DbSet<PushDevice> PushDevices { get; }
    DbSet<Broadcast> Broadcasts { get; }
}
