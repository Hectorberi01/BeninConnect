using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Voyages.Application;

public sealed class GetRouteAlertsHandler(IVoyagesDb db, ICurrentUser me) : IRequestHandler<GetRouteAlertsQuery, IReadOnlyList<RouteAlertDto>>
{
    public async Task<IReadOnlyList<RouteAlertDto>> Handle(GetRouteAlertsQuery q, CancellationToken ct) =>
        (await db.Alerts.AsNoTracking().Where(a => a.UserId == me.Id).OrderBy(a => a.CreatedAt).ToListAsync(ct)).Select(AlertSupport.ToDto).ToList();
}
