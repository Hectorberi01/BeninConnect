using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Voyages.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Voyages.Application.Abstractions;
using BeninConnect.Modules.Voyages.Domain.Enums;

namespace BeninConnect.Modules.Voyages.Application.Background;

/// <summary>Tâche horaire : rappels de la veille, trajets partis, trajets des voyageurs suspendus masqués.</summary>
public sealed class TripLifecycle(IVoyagesDb db, IMemberAdministration memberAdmin, TimeProvider clock)
{
    public async Task<int> RunAsync(CancellationToken ct)
    {
        var changes = await SendRemindersAsync(ct);
        changes += await MarkDepartedAsync(ct);
        changes += await SyncSuspendedAsync(ct);
        return changes;
    }

    /// <summary>Veille du départ : le voyageur et ses expéditeurs acceptés sont prévenus (une seule fois).</summary>
    public async Task<int> SendRemindersAsync(CancellationToken ct)
    {
        var now = clock.GetUtcNow();
        var tomorrow = Trip.Today(now).AddDays(1);
        var trips = await db.Trips.Include(t => t.Bookings)
            .Where(t => (t.Status == TripStatus.Open || t.Status == TripStatus.Full) && t.DepartureDate == tomorrow && t.ReminderSentAt == null)
            .ToListAsync(ct);
        foreach (var trip in trips)
        {
            trip.MarkReminderSent(now); // DepartureTomorrow : voyageur et expéditeurs acceptés prévenus
        }

        await db.SaveChangesAsync(ct);
        return trips.Count;
    }

    /// <summary>Lendemain du départ : trajet parti, demandes sans réponse annulées.</summary>
    public async Task<int> MarkDepartedAsync(CancellationToken ct)
    {
        var now = clock.GetUtcNow();
        var today = Trip.Today(now);
        var trips = await db.Trips.Include(t => t.Bookings)
            .Where(t => (t.Status == TripStatus.Open || t.Status == TripStatus.Full) && t.DepartureDate < today).ToListAsync(ct);
        foreach (var trip in trips)
        {
            trip.MarkDeparted(now); // BookingExpired : chaque expéditeur sans réponse est prévenu
        }

        await db.SaveChangesAsync(ct);

        return trips.Count;
    }

    /// <summary>
    /// Trajets à venir des voyageurs suspendus masqués, rétablis à la levée de la suspension.
    /// Le contrat Identity n'expose la suspension que par l'export des membres : appelé une fois par heure seulement.
    /// </summary>
    public async Task<int> SyncSuspendedAsync(CancellationToken ct)
    {
        var now = clock.GetUtcNow();
        var today = Trip.Today(now);
        var trips = await db.Trips
            .Where(t => (t.Status == TripStatus.Open || t.Status == TripStatus.Full) && t.DepartureDate >= today
                        && (t.HiddenReason == TripHiddenReason.None || t.HiddenReason == TripHiddenReason.Suspended))
            .ToListAsync(ct);
        if (trips.Count == 0)
        {
            return 0;
        }

        var suspended = (await memberAdmin.GetExportRowsAsync(ct)).Where(m => m.IsSuspended).Select(m => m.Id).ToHashSet();
        var changed = 0;
        foreach (var trip in trips)
        {
            if (suspended.Contains(trip.TravelerId) && trip.HiddenReason == TripHiddenReason.None)
            {
                trip.Hide(TripHiddenReason.Suspended, "Compte suspendu", now);
                changed++;
            }
            else if (!suspended.Contains(trip.TravelerId) && trip.HiddenReason == TripHiddenReason.Suspended)
            {
                trip.Show(now);
                changed++;
            }
        }

        await db.SaveChangesAsync(ct);
        return changed;
    }
}
