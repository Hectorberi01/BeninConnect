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

public sealed class ShowTripHandler(IVoyagesDb db, IAdminSession admin, TimeProvider clock, VoyageReportsCloser reportsCloser, AdminVoyageViews adminViews) : IRequestHandler<ShowTripCommand, AdminTripDetailDto>
{
    public async Task<AdminTripDetailDto> Handle(ShowTripCommand c, CancellationToken ct)
    {
        var trip = await db.Trips.FirstOrDefaultAsync(t => t.Id == c.Id, ct) ?? throw new NotFoundException("Trajet");
        trip.Show(clock.GetUtcNow());
        await reportsCloser.CloseReportsAsync(VoyageReportTarget.Trip, trip.Id, "Trajet rétabli", ct);
        await db.SaveChangesAsync(ct);
        await admin.LogAsync("Trajet rétabli", "Trip", trip.Id, VoyagesFormat.Route(trip), ct);
        return await adminViews.DetailAsync(trip.Id, ct);
    }
}
