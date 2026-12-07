using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Modules.Voyages.Application.Abstractions;

namespace BeninConnect.Modules.Voyages.Application.Notifications;

// Notifications tirées des événements de domaine de Voyages, publiées dans la transaction de l'agrégat.

/// <summary>Trajet d'une réservation : déjà suivi dans la requête, donc sans requête de plus.</summary>
public sealed class BookingTrips(IVoyagesDb db)
{
    public async Task<Trip> OfAsync(Booking booking, CancellationToken ct) =>
        await db.Trips.FindAsync([booking.TripId], ct) ?? throw new InvalidOperationException($"Trajet {booking.TripId} introuvable.");
}
