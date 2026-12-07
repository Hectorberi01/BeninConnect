using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Voyages.Application.Abstractions;
using BeninConnect.Modules.Voyages.Application.Commands;
using BeninConnect.Modules.Voyages.Application.Dtos;
using BeninConnect.Modules.Voyages.Domain.Enums;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Voyages.Application.AdminVoyages.Handlers;

public sealed class HideTripHandler(IVoyagesDb db, IAdminSession admin, TimeProvider clock, VoyageReportsCloser reportsCloser, AdminVoyageViews adminViews) : IRequestHandler<HideTripCommand, AdminTripDetailDto>
{
    public async Task<AdminTripDetailDto> Handle(HideTripCommand c, CancellationToken ct)
    {
        var reason = VoyageRules.Reason(c.Reason);
        var trip = await db.Trips.FirstOrDefaultAsync(t => t.Id == c.Id, ct) ?? throw new NotFoundException("Trajet");
        trip.Hide(TripHiddenReason.Admin, reason, clock.GetUtcNow());
        await reportsCloser.CloseReportsAsync(VoyageReportTarget.Trip, trip.Id, $"Trajet masqué : {reason}", ct);
        await db.SaveChangesAsync(ct);
        await admin.LogAsync("Trajet masqué", "Trip", trip.Id, reason, ct);
        return await adminViews.DetailAsync(trip.Id, ct);
    }
}
