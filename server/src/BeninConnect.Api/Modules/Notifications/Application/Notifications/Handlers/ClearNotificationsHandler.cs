using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Notifications.Application.Commands;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Notifications.Application.Notifications.Handlers;

public sealed class ClearNotificationsHandler(INotificationsDb db, ICurrentUser me) : IRequestHandler<ClearNotificationsCommand, CountDto>
{
    public async Task<CountDto> Handle(ClearNotificationsCommand request, CancellationToken ct)
    {
        var query = db.Notifications.Where(n => n.UserId == me.Id);
        if (request.Category is { } category)
        {
            query = query.Where(n => n.Category == category);
        }

        return new CountDto(await query.ExecuteDeleteAsync(ct));
    }
}
