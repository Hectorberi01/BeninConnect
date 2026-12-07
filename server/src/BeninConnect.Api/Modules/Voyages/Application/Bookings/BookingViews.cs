using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Voyages.Application.Abstractions;
using BeninConnect.Modules.Voyages.Domain.Enums;
using BeninConnect.Shared.Application.Common;

namespace BeninConnect.Modules.Voyages.Application.Bookings;

/// <summary>Réservations vues par un membre : participants, avis déjà laissé, code de remise.</summary>
public sealed class BookingViews(IVoyagesDb db, IMemberDirectory memberDirectory, ICurrentUser viewer)
{
    /// <summary>Une réservation vue par le membre connecté.</summary>
    public async Task<BookingDto> DescribeAsync(Booking booking, Trip trip, CancellationToken ct) =>
        (await DescribeAsync(viewer.Id, [booking], [trip], ct))[0];

    public async Task<string> NameAsync(Guid userId, CancellationToken ct) =>
        VoyagesFormat.ShortName((await memberDirectory.GetNamesAsync([userId], ct)).GetValueOrDefault(userId));

    public async Task<List<BookingDto>> DescribeAsync(Guid me, IReadOnlyList<Booking> bookings,
        IReadOnlyList<Trip> trips, CancellationToken ct)
    {
        if (bookings.Count == 0)
        {
            return [];
        }

        var tripById = trips.ToDictionary(t => t.Id);
        var people = await VoyagesFormat.PeopleAsync(memberDirectory, bookings.SelectMany(b => new[] { b.SenderId, b.TravelerId }), ct);
        var ids = bookings.Select(b => b.Id).ToList();
        var myReviews = await db.Reviews.AsNoTracking().Where(r => ids.Contains(r.BookingId) && r.AuthorId == me)
            .ToDictionaryAsync(r => r.BookingId, r => r.Id, ct);
        return bookings.Select(b =>
        {
            var trip = tripById[b.TripId];
            var reviewId = myReviews.TryGetValue(b.Id, out var id) ? id : (Guid?)null;
            var iAmTraveler = b.TravelerId == me;
            return new BookingDto(b.Id, b.TripId, trip.FromCity, trip.ToCity, trip.DepartureDate, trip.Status, VoyagesFormat.Person(people, b.SenderId),
                VoyagesFormat.Person(people, b.TravelerId), iAmTraveler, b.WeightKg, b.Category, b.Description, b.Status, b.DeclineReason, b.ConversationId,
                b.CodeIssuedAt is not null && b.Status == BookingStatus.Accepted, b.CodeLocked,
                Math.Max(0, VoyageRules.DeliveryCodeAttempts - b.DeliveryAttempts), b.CreatedAt, b.RespondedAt, b.DeliveredAt, b.DisputeReason,
                b.ResolutionNote, b.Status == BookingStatus.Delivered && reviewId is null, reviewId);
        }).ToList();
    }
}
