using BeninConnect.Shared.Application;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Voyages.Application.Queries;

public sealed record GetRouteAlertsQuery : IQuery<IReadOnlyList<RouteAlertDto>>;
