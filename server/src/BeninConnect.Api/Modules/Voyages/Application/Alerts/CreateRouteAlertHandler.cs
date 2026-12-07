using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Voyages.Application.Abstractions;
using BeninConnect.Modules.Voyages.Application.Commands;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Voyages.Application.Alerts;

public sealed class CreateRouteAlertHandler(IVoyagesDb db, ICurrentUser me, TimeProvider clock) : IRequestHandler<CreateRouteAlertCommand, RouteAlertDto>
{
    public async Task<RouteAlertDto> Handle(CreateRouteAlertCommand c, CancellationToken ct)
    {
        if (await db.Alerts.CountAsync(a => a.UserId == me.Id, ct) >= VoyageRules.MaxAlertsPerMember)
        {
            throw new DomainException($"{VoyageRules.MaxAlertsPerMember} alertes au plus : supprimez-en une.");
        }

        var alert = RouteAlert.Create(
            me.Id, 
            c.FromCountry, 
            c.FromCity, 
            c.ToCountry, 
            c.ToCity, 
            c.After, 
            c.Before, 
            clock.GetUtcNow());
        
        db.Alerts.Add(alert);
        await db.SaveChangesAsync(ct);
        return AlertSupport.ToDto(alert);
    }
}
