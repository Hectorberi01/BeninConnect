using BeninConnect.Modules.Notifications.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Notifications.Application.Commands;
using BeninConnect.Modules.Notifications.Application.Notifications;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Notifications.Application.Push;

public sealed class RegisterPushDeviceHandler(INotificationsDb db, ICurrentUser me, TimeProvider clock) : IRequestHandler<RegisterPushDeviceCommand, bool>
{
    public async Task<bool> Handle(RegisterPushDeviceCommand request, CancellationToken ct)
    {
        var muted = request.MutedCategories ?? [];
        var device = await db.PushDevices.FirstOrDefaultAsync(d => d.Token == request.Token, ct);
        if (device is null)
        {
            db.PushDevices.Add(PushDevice.Register(Guid.NewGuid(), me.Id, request.Token, request.Platform, muted, clock.GetUtcNow()));
        }
        else
        {
            device.Refresh(me.Id, request.Platform, muted, clock.GetUtcNow());
        }

        await db.SaveChangesAsync(ct);
        return true;
    }
}
