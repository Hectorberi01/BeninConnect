using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Voyages.Application;

public sealed class DeleteRouteAlertHandler(IVoyagesDb db, ICurrentUser me) : IRequestHandler<DeleteRouteAlertCommand, bool>
{
    public async Task<bool> Handle(DeleteRouteAlertCommand c, CancellationToken ct)
    {
        var deleted = await db.Alerts.Where(a => a.Id == c.Id && a.UserId == me.Id).ExecuteDeleteAsync(ct);
        return deleted > 0 ? true : throw new NotFoundException("Alerte");
    }
}
