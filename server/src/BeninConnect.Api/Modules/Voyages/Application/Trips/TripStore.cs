using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Voyages.Application.Abstractions;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Voyages.Application.Trips;

/// <summary>Chargement des trajets (visibles ou à soi) et enregistrement avec conflit de version.</summary>
public sealed class TripStore(IVoyagesDb db, IMemberRelations memberRelations, ICurrentUser me)
{
    public async Task<Trip> VisibleTripAsync(Guid id, CancellationToken ct)
    {
        var trip = await db.Trips.AsNoTracking().Include(t => t.Bookings).FirstOrDefaultAsync(t => t.Id == id, ct) ?? throw new NotFoundException("Trajet");
        if (trip.TravelerId == me.Id)
        {
            return trip;
        }

        if (!trip.IsVisible || (await memberRelations.GetBlockedRelationsAsync(me.Id, ct)).Contains(trip.TravelerId))
        {
            throw new NotFoundException("Trajet");
        }

        return trip;
    }

    public async Task<Trip> OwnTripAsync(Guid id, CancellationToken ct) =>
        await db.Trips.Include(t => t.Bookings).FirstOrDefaultAsync(t => t.Id == id && t.TravelerId == me.Id, ct) ?? throw new NotFoundException("Trajet");

    public async Task SaveAsync(CancellationToken ct)
    {
        try
        {
            await db.SaveChangesAsync(ct);
        }
        catch (DbUpdateConcurrencyException)
        {
            throw new ConflictException("Le trajet vient d'être modifié : rechargez et réessayez.");
        }
    }
}
