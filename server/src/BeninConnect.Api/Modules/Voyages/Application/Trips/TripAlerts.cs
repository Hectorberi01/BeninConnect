using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Voyages.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Voyages.Application.Abstractions;

namespace BeninConnect.Modules.Voyages.Application.Trips;

/// <summary>Alertes de trajet : prévient les membres dont l'alerte correspond.</summary>
public sealed class TripAlerts(IVoyagesDb db, IMemberRelations memberRelations, TimeProvider clock, VoyagesNotifier voyagesNotifier)
{
    /// <summary>Alertes correspondantes : une notification par membre (hors voyageur et membres bloqués).</summary>
    public async Task NotifyAlertsAsync(Trip trip, CancellationToken ct)
    {
        var alerts = await db.Alerts.Where(a => a.FromCountry == trip.FromCountry && a.ToCountry == trip.ToCountry && a.UserId != trip.TravelerId)
            .ToListAsync(ct);
        var matching = alerts.Where(a => a.Matches(trip)).ToList();
        if (matching.Count == 0)
        {
            return;
        }

        var blocked = await memberRelations.GetBlockedRelationsAsync(trip.TravelerId, ct);
        var now = clock.GetUtcNow();
        var notified = new HashSet<Guid>();
        foreach (var alert in matching.Where(a => !blocked.Contains(a.UserId)))
        {
            alert.MarkNotified(now);
            if (notified.Add(alert.UserId))
            {
                await voyagesNotifier.NotifyProfileAsync(alert.UserId, "Un membre part bientôt",
                    $"{VoyagesFormat.Route(trip)} le {VoyagesFormat.Day(trip.DepartureDate)} : {trip.CapacityKg:0.#} kg disponibles.", trip.TravelerId, ct);
            }
        }

        await db.SaveChangesAsync(ct);
    }
}
