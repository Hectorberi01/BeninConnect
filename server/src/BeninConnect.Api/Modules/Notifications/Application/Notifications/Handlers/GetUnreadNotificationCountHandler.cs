using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Notifications.Application.Queries;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Notifications.Application.Notifications.Handlers;

public sealed class GetUnreadNotificationCountHandler(INotificationsDb db, ICurrentUser me) : IRequestHandler<GetUnreadNotificationCountQuery, CountDto>
{
    public async Task<CountDto> Handle(GetUnreadNotificationCountQuery request, CancellationToken ct) =>
        new(await db.Notifications.CountAsync(n => n.UserId == me.Id && !n.IsRead, ct));
}
