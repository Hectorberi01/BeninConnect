using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Notifications.Application.Commands;
using BeninConnect.Modules.Notifications.Application.Notifications;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Notifications.Application.Push;

/// <summary>Déconnexion : le téléphone ne reçoit plus les notifications de ce compte.</summary>
public sealed class UnregisterPushDeviceHandler(INotificationsDb db, ICurrentUser me) : IRequestHandler<UnregisterPushDeviceCommand, bool>
{
    public async Task<bool> Handle(UnregisterPushDeviceCommand request, CancellationToken ct)
    {
        var device = await db.PushDevices.FirstOrDefaultAsync(d => d.Token == request.Token && d.UserId == me.Id, ct);
        if (device is not null)
        {
            db.PushDevices.Remove(device);
            await db.SaveChangesAsync(ct);
        }

        return true;
    }
}
