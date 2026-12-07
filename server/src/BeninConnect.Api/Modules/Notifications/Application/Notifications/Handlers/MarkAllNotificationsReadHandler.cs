using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Notifications.Application.Commands;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Notifications.Application.Notifications.Handlers;

public sealed class MarkAllNotificationsReadHandler(INotificationsDb db, ICurrentUser me) : IRequestHandler<MarkAllNotificationsReadCommand, CountDto>
{
    public async Task<CountDto> Handle(MarkAllNotificationsReadCommand request, CancellationToken ct)
    {
        var unread = await db.Notifications.Where(n => n.UserId == me.Id && !n.IsRead).ToListAsync(ct);
        foreach (var n in unread)
        {
            n.MarkRead();
        }

        await db.SaveChangesAsync(ct);
        return new CountDto(unread.Count);
    }
}
