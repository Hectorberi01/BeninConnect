using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Voyages.Application.Abstractions;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Voyages.Application.Bookings;

/// <summary>Réservations du membre connecté (expéditeur ou voyageur) et enregistrement avec conflit de version.</summary>
public sealed class BookingStore(IVoyagesDb db, ICurrentUser me)
{
    /// <summary>Réservation visible de l'expéditeur et du voyageur seulement.</summary>
    public async Task<(Trip Trip, Booking Booking)> LoadAsync(Guid bookingId, CancellationToken ct)
    {
        var tripId = await db.Bookings.Where(b => b.Id == bookingId && (b.SenderId == me.Id || b.TravelerId == me.Id)).Select(b => (Guid?)b.TripId)
            .FirstOrDefaultAsync(ct) ?? throw new NotFoundException("Réservation");
        var trip = await db.Trips.Include(t => t.Bookings).FirstAsync(t => t.Id == tripId, ct);
        return (trip, trip.Find(bookingId) ?? throw new NotFoundException("Réservation"));
    }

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
