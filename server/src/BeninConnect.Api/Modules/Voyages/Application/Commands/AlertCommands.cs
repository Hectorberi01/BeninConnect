using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Voyages.Application;

public sealed record CreateRouteAlertCommand(
    string FromCountry, 
    string? FromCity, 
    string ToCountry, 
    string? ToCity, 
    DateOnly? After, 
    DateOnly? Before)
    : ICommand<RouteAlertDto>;

public sealed record DeleteRouteAlertCommand(Guid Id) : ICommand<bool>;
