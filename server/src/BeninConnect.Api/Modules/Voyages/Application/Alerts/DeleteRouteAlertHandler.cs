using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Voyages.Application.Abstractions;
using BeninConnect.Modules.Voyages.Application.Commands;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Voyages.Application.Alerts;

public sealed class DeleteRouteAlertHandler(IVoyagesDb db, ICurrentUser me) : IRequestHandler<DeleteRouteAlertCommand, bool>
{
    public async Task<bool> Handle(DeleteRouteAlertCommand c, CancellationToken ct)
    {
        var deleted = await db.Alerts.Where(a => a.Id == c.Id && a.UserId == me.Id).ExecuteDeleteAsync(ct);
        return deleted > 0 ? true : throw new NotFoundException("Alerte");
    }
}
