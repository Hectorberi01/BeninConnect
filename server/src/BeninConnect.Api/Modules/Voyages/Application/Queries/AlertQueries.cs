using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Voyages.Application;

public sealed record GetRouteAlertsQuery : IQuery<IReadOnlyList<RouteAlertDto>>;
