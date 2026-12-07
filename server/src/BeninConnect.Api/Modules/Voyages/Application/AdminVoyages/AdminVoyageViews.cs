using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Voyages.Application.Abstractions;
using BeninConnect.Modules.Voyages.Application.Dtos;
using BeninConnect.Modules.Voyages.Domain.Enums;

namespace BeninConnect.Modules.Voyages.Application.AdminVoyages;

/// <summary>Trajets, réservations, signalements et avis vus par la console.</summary>
public sealed class AdminVoyageViews(IVoyagesDb db, IMemberDirectory memberDirectory)
{
    public async Task<AdminTripDetailDto> DetailAsync(Guid id, CancellationToken ct)
    {
        var trip = await db.Trips.AsNoTracking().Include(t => t.Bookings).FirstOrDefaultAsync(t => t.Id == id, ct) ?? throw new NotFoundException("Trajet");
        var bookingIds = trip.Bookings.Select(b => b.Id).ToList();
        var reviews = await db.Reviews.AsNoTracking().Where(r => r.TripId == trip.Id).OrderByDescending(r => r.CreatedAt).ToListAsync(ct);
        var reviewIds = reviews.Select(r => r.Id).ToList();
        var reports = await db.Reports.AsNoTracking()
            .Where(r => (r.TargetType == VoyageReportTarget.Trip && r.TargetId == trip.Id)
                        || (r.TargetType == VoyageReportTarget.Booking && bookingIds.Contains(r.TargetId))
                        || (r.TargetType == VoyageReportTarget.Review && reviewIds.Contains(r.TargetId)))
            .OrderByDescending(r => r.CreatedAt).ToListAsync(ct);
        return new AdminTripDetailDto((await TripsAsync([trip], ct))[0], trip.AcceptedCategories, trip.PricePerKg, trip.Currency, trip.DropOffZones, trip.Notes,
            await BookingsAsync(trip.Bookings.OrderByDescending(b => b.CreatedAt).ToList(), ct), await ReportsAsync(reports, ct), await ReviewsAsync(reviews, ct));
    }

    public async Task<List<AdminTripDto>> TripsAsync(IReadOnlyList<Trip> trips, CancellationToken ct)
    {
        var names = await memberDirectory.GetNamesAsync(trips.Select(t => t.TravelerId), ct);
        return trips.Select(t => new AdminTripDto(t.Id, t.TravelerId, names.GetValueOrDefault(t.TravelerId) ?? "Membre supprimé", t.FromCountry, t.FromCity,
            t.ToCountry, t.ToCity, t.DepartureDate, t.CapacityKg, t.ReservedKg, t.Status, t.HiddenReason, t.HiddenNote, t.ReportCount, t.Bookings.Count,
            t.CreatedAt)).ToList();
    }

    public async Task<List<AdminBookingDto>> BookingsAsync(IReadOnlyList<Booking> bookings, CancellationToken ct)
    {
        var tripIds = bookings.Select(b => b.TripId).Distinct().ToList();
        var trips = await db.Trips.AsNoTracking().Where(t => tripIds.Contains(t.Id)).ToDictionaryAsync(t => t.Id, ct);
        var names = await memberDirectory.GetNamesAsync(bookings.SelectMany(b => new[] { b.SenderId, b.TravelerId }), ct);
        return bookings.Select(b =>
        {
            var trip = trips.GetValueOrDefault(b.TripId);
            return new AdminBookingDto(b.Id, b.TripId, trip is null ? "Trajet supprimé" : VoyagesFormat.Route(trip), trip?.DepartureDate ?? default, b.SenderId,
                names.GetValueOrDefault(b.SenderId) ?? "Membre supprimé", b.TravelerId, names.GetValueOrDefault(b.TravelerId) ?? "Membre supprimé", b.WeightKg,
                b.Category, b.Description, b.Status, b.StatusBeforeDispute, b.DisputeReason, b.DisputedBy, b.DisputedAt, b.ResolutionNote, b.DeliveryAttempts,
                b.CreatedAt, b.DeliveredAt);
        }).ToList();
    }

    public async Task<List<AdminVoyageReportDto>> ReportsAsync(IReadOnlyList<TripReport> reports, CancellationToken ct)
    {
        var names = await memberDirectory.GetNamesAsync(reports.Select(r => r.AuthorId), ct);
        var tripIds = reports.Where(r => r.TargetType == VoyageReportTarget.Trip).Select(r => r.TargetId).ToList();
        var bookingIds = reports.Where(r => r.TargetType == VoyageReportTarget.Booking).Select(r => r.TargetId).ToList();
        var reviewIds = reports.Where(r => r.TargetType == VoyageReportTarget.Review).Select(r => r.TargetId).ToList();
        var bookingTrips = await db.Bookings.AsNoTracking().Where(b => bookingIds.Contains(b.Id)).ToDictionaryAsync(b => b.Id, b => b.TripId, ct);
        var reviews = await db.Reviews.AsNoTracking().Where(r => reviewIds.Contains(r.Id)).ToDictionaryAsync(r => r.Id, ct);
        var allTripIds = tripIds.Concat(bookingTrips.Values).Concat(reviews.Values.Select(r => r.TripId)).Distinct().ToList();
        var trips = await db.Trips.AsNoTracking().Where(t => allTripIds.Contains(t.Id)).ToDictionaryAsync(t => t.Id, ct);
        return reports.Select(r =>
        {
            Guid? tripId = r.TargetType switch
            {
                VoyageReportTarget.Trip => r.TargetId,
                VoyageReportTarget.Booking => bookingTrips.TryGetValue(r.TargetId, out var t) ? t : null,
                _ => reviews.TryGetValue(r.TargetId, out var rv) ? rv.TripId : null
            };
            var route = tripId is { } id && trips.TryGetValue(id, out var trip) ? VoyagesFormat.Route(trip) : "supprimé";
            var label = r.TargetType switch
            {
                VoyageReportTarget.Trip => $"Trajet {route}",
                VoyageReportTarget.Booking => $"Réservation ({route})",
                _ => reviews.TryGetValue(r.TargetId, out var review) ? $"Avis {review.Rating}/5 ({route})" : "Avis supprimé"
            };
            return new AdminVoyageReportDto(r.Id, r.TargetType, r.TargetId, label, tripId, r.AuthorId, names.GetValueOrDefault(r.AuthorId) ?? "Membre supprimé",
                r.Reason, r.CreatedAt, r.Handled, r.Decision);
        }).ToList();
    }

    public async Task<List<AdminVoyageReviewDto>> ReviewsAsync(IReadOnlyList<TripReview> reviews, CancellationToken ct)
    {
        var names = await memberDirectory.GetNamesAsync(reviews.SelectMany(r => new[] { r.AuthorId, r.TargetId }), ct);
        return reviews.Select(r => new AdminVoyageReviewDto(r.Id, r.BookingId, names.GetValueOrDefault(r.AuthorId) ?? "Membre supprimé",
            names.GetValueOrDefault(r.TargetId) ?? "Membre supprimé", r.AboutTraveler, r.Rating, r.Comment, r.IsHidden, r.HiddenReason, r.ReportCount,
            r.CreatedAt)).ToList();
    }
}
