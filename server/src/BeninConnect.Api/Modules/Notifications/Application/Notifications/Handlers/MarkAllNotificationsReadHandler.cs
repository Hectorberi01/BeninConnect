using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Notifications.Application;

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
