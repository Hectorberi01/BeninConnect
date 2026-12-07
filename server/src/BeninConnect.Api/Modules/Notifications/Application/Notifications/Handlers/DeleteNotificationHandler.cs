using BeninConnect.Modules.Notifications.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Notifications.Application;

public sealed class DeleteNotificationHandler(INotificationsDb db, ICurrentUser me) : IRequestHandler<DeleteNotificationCommand, CountDto>
{
    public async Task<CountDto> Handle(DeleteNotificationCommand request, CancellationToken ct)
    {
        var deleted = await db.Notifications.Where(n => n.Id == request.Id && n.UserId == me.Id).ExecuteDeleteAsync(ct);
        return deleted == 0 ? throw new NotFoundException("Notification") : new CountDto(deleted);
    }
}
