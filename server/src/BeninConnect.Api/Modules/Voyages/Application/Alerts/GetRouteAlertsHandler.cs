using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Voyages.Application.Abstractions;
using BeninConnect.Modules.Voyages.Application.Queries;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Voyages.Application.Alerts;

public sealed class GetRouteAlertsHandler(IVoyagesDb db, ICurrentUser me) : IRequestHandler<GetRouteAlertsQuery, IReadOnlyList<RouteAlertDto>>
{
    public async Task<IReadOnlyList<RouteAlertDto>> Handle(GetRouteAlertsQuery q, CancellationToken ct) =>
        (await db.Alerts.AsNoTracking().Where(a => a.UserId == me.Id).OrderBy(a => a.CreatedAt).ToListAsync(ct)).Select(AlertSupport.ToDto).ToList();
}
