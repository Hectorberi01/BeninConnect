using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Notifications.Application;

public sealed class GetUnreadNotificationCountHandler(INotificationsDb db, ICurrentUser me) : IRequestHandler<GetUnreadNotificationCountQuery, CountDto>
{
    public async Task<CountDto> Handle(GetUnreadNotificationCountQuery request, CancellationToken ct) =>
        new(await db.Notifications.CountAsync(n => n.UserId == me.Id && !n.IsRead, ct));
}
