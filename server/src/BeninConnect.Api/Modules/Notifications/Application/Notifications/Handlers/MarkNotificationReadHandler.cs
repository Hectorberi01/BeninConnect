using BeninConnect.Modules.Notifications.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Notifications.Application;

public sealed class MarkNotificationReadHandler(INotificationsDb db, ICurrentUser me) : IRequestHandler<MarkNotificationReadCommand, NotificationDto>
{
    public async Task<NotificationDto> Handle(MarkNotificationReadCommand request, CancellationToken ct)
    {
        var notification = await db.Notifications.FirstOrDefaultAsync(n => n.Id == request.Id && n.UserId == me.Id, ct)
                           ?? throw new NotFoundException("Notification");
        notification.MarkRead();
        await db.SaveChangesAsync(ct);
        return notification.ToDto();
    }
}
