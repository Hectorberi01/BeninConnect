using BeninConnect.Modules.Notifications.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Notifications.Application;

public interface INotificationsDb : IModuleDb
{
    DbSet<Notification> Notifications { get; }
    DbSet<PushDevice> PushDevices { get; }
    DbSet<Broadcast> Broadcasts { get; }
}
