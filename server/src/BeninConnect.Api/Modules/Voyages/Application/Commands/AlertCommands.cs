using BeninConnect.Shared.Application;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Voyages.Application.Commands;

public sealed record CreateRouteAlertCommand(
    string FromCountry, 
    string? FromCity, 
    string ToCountry, 
    string? ToCity, 
    DateOnly? After, 
    DateOnly? Before)
    : ICommand<RouteAlertDto>;

public sealed record DeleteRouteAlertCommand(Guid Id) : ICommand<bool>;
