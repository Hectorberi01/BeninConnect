using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Identity.Contracts.Events;
using BeninConnect.Modules.Voyages.Application.Abstractions;
using BeninConnect.Modules.Voyages.Domain.Enums;
using BeninConnect.Shared.Application.IntegrationEvents;

namespace BeninConnect.Modules.Voyages.Application.Background;

/// <summary>Compte supprimé : ses trajets, réservations, avis, alertes et signalements sont effacés ; l'autre partie est prévenue.</summary>
public sealed class DeleteMemberVoyages(IVoyagesDb db, TimeProvider clock, VoyagesNotifier voyagesNotifier) : IIntegrationEventHandler<MemberDeleted>
{
    public async Task Handle(MemberDeleted e, CancellationToken ct)
    {
        var now = clock.GetUtcNow();
        var notices = new List<(Guid UserId, string Title, string Body)>();

        // Ses trajets : les expéditeurs en cours sont prévenus
        var trips = await db.Trips.Include(t => t.Bookings).Where(t => t.TravelerId == e.UserId).ToListAsync(ct);
        foreach (var trip in trips)
        {
            notices.AddRange(trip.Bookings.Where(b => b.IsActive).Select(b =>
                (b.SenderId, "Trajet annulé", $"Le voyageur a supprimé son compte : votre réservation sur {VoyagesFormat.Route(trip)} est annulée.")));
        }

        // Ses réservations sur les trajets des autres : les voyageurs en cours sont prévenus, les kilos libérés
        var sent = await db.Bookings.Where(b => b.SenderId == e.UserId && b.TravelerId != e.UserId).ToListAsync(ct);
        var otherTripIds = sent.Select(b => b.TripId).Distinct().ToList();
        var otherTrips = await db.Trips.Include(t => t.Bookings).Where(t => otherTripIds.Contains(t.Id)).ToListAsync(ct);
        foreach (var booking in sent.Where(b => b.IsActive))
        {
            var trip = otherTrips.First(t => t.Id == booking.TripId);
            if (booking.Status is BookingStatus.Pending or BookingStatus.Accepted)
            {
                trip.CancelBookingOfDeletedSender(booking.Id, now); // BookingCancelledBySenderDeletion : le voyageur est prévenu
            }
            else
            {
                // Litige en cours : rien à annuler, le voyageur est prévenu quand même
                notices.Add((trip.TravelerId, "Réservation annulée", $"Un expéditeur a supprimé son compte : sa réservation sur {VoyagesFormat.Route(trip)} est annulée."));
            }
        }

        foreach (var (userId, title, body) in notices.Where(n => n.UserId != e.UserId))
        {
            await voyagesNotifier.NotifyAsync(userId, title, body, null, ct);
        }

        await db.SaveChangesAsync(ct);

        var tripIds = trips.Select(t => t.Id).ToList();
        var bookingIds = trips.SelectMany(t => t.Bookings).Select(b => b.Id).Concat(sent.Select(b => b.Id)).ToList();
        var reviewIds = await db.Reviews.Where(r => bookingIds.Contains(r.BookingId) || r.AuthorId == e.UserId || r.TargetId == e.UserId)
            .Select(r => r.Id).ToListAsync(ct);
        await db.Reports.Where(r => r.AuthorId == e.UserId
                                    || (r.TargetType == VoyageReportTarget.Trip && tripIds.Contains(r.TargetId))
                                    || (r.TargetType == VoyageReportTarget.Booking && bookingIds.Contains(r.TargetId))
                                    || (r.TargetType == VoyageReportTarget.Review && reviewIds.Contains(r.TargetId))).ExecuteDeleteAsync(ct);
        await db.Reviews.Where(r => reviewIds.Contains(r.Id)).ExecuteDeleteAsync(ct);
        await db.Bookings.Where(b => bookingIds.Contains(b.Id)).ExecuteDeleteAsync(ct);
        await db.Trips.Where(t => tripIds.Contains(t.Id)).ExecuteDeleteAsync(ct);
        await db.Alerts.Where(a => a.UserId == e.UserId).ExecuteDeleteAsync(ct);
    }
}
