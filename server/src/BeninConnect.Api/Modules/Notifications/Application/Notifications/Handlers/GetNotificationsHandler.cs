using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Notifications.Application.Dtos;
using BeninConnect.Modules.Notifications.Application.Queries;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Notifications.Application.Notifications.Handlers;

public sealed class GetNotificationsHandler(INotificationsDb db, ICurrentUser me) : IRequestHandler<GetNotificationsQuery, IReadOnlyList<NotificationDto>>
{
    public async Task<IReadOnlyList<NotificationDto>> Handle(GetNotificationsQuery request, CancellationToken ct)
    {
        var query = db.Notifications.AsNoTracking().Where(n => n.UserId == me.Id);
        if (request.Category is { } category)
        {
            query = query.Where(n => n.Category == category);
        }

        return (await query.OrderByDescending(n => n.CreatedAt).Take(100).ToListAsync(ct)).Select(n => n.ToDto()).ToList();
    }
}
