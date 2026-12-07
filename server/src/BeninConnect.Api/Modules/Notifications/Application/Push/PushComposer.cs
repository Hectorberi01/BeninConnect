using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Notifications.Application.Dtos;
using BeninConnect.Modules.Notifications.Application.Notifications;

namespace BeninConnect.Modules.Notifications.Application.Push;

/// <summary>Construit les messages d'une notification : téléphones du membre qui acceptent la catégorie, pastille = non lues.</summary>
public sealed class PushComposer(INotificationsDb db, IPushSender sender)
{
    public async Task SendAsync(PushRequest request, CancellationToken ct)
    {
        var devices = (await db.PushDevices.Where(d => d.UserId == request.UserId).ToListAsync(ct))
            .Where(d => d.Accepts(request.Category)).ToList();
        if (devices.Count == 0)
        {
            return;
        }

        var unread = await db.Notifications.CountAsync(n => n.UserId == request.UserId && !n.IsRead, ct);
        var data = new Dictionary<string, string?>
        {
            ["notificationId"] = request.NotificationId.ToString(),
            ["category"] = request.Category.ToString(),
            ["target"] = request.Target.ToString(),
            ["targetId"] = request.TargetId?.ToString()
        };

        var invalid = await sender.SendAsync(devices.Select(d => new PushMessage(d.Token, request.Title, request.Body, unread, data)).ToList(), ct);
        if (invalid.Count > 0)
        {
            db.PushDevices.RemoveRange(devices.Where(d => invalid.Contains(d.Token)));
            await db.SaveChangesAsync(ct);
        }
    }
}
