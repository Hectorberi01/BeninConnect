using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Application.Common;

namespace BeninConnect.Modules.Voyages.Application.Alerts;

/// <summary>Alertes de trajet : au plus 5 par membre. Outils communs à ses handlers.</summary>
public sealed class AlertSupport()
{
    public static RouteAlertDto ToDto(RouteAlert a) => new(
        a.Id, 
        a.FromCountry, 
        a.FromCity, 
        a.ToCountry, 
        a.ToCity, 
        a.After, 
        a.Before, 
        a.CreatedAt);
}
