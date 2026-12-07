using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Voyages.Application.Abstractions;
using BeninConnect.Modules.Voyages.Application.Bookings;
using BeninConnect.Modules.Voyages.Application.Dtos;
using BeninConnect.Modules.Voyages.Domain.Enums;
using BeninConnect.Shared.Application.Common;

namespace BeninConnect.Modules.Voyages.Application.Trips;

/// <summary>Trajets vus par le membre connecté : cartes et fiche détaillée.</summary>
public sealed class TripViews(IMemberDirectory memberDirectory, ICurrentUser me, TimeProvider clock, TravelerScores travelerScores, BookingViews bookingViews)
{
    public async Task<List<TripCardDto>> CardsAsync(IReadOnlyList<Trip> trips, CancellationToken ct)
    {
        var people = await VoyagesFormat.PeopleAsync(memberDirectory, trips.Select(t => t.TravelerId), ct);
        var scores = await travelerScores.ScoresAsync(trips.Select(t => t.TravelerId), ct);
        return trips.Select(t => Card(t, VoyagesFormat.Person(people, t.TravelerId), scores[t.TravelerId])).ToList();
    }

    public TripCardDto Card(Trip t, PersonDto traveler, TravelerScore score) =>
        new(t.Id, traveler, t.FromCountry, t.FromCity, t.ToCountry, t.ToCity, t.DepartureDate, t.CapacityKg, t.RemainingKg, t.PricePerKg, t.Currency,
            t.AcceptedCategories, t.Status, score.RatingAverage, score.RatingCount, score.Trusted, t.TravelerId == me.Id);

    public async Task<TripDetailDto> DetailAsync(Trip trip, CancellationToken ct)
    {
        var card = (await CardsAsync([trip], ct))[0];
        var score = (await travelerScores.ScoresAsync([trip.TravelerId], ct))[trip.TravelerId];
        var mine = trip.Bookings.Where(b => b.SenderId == me.Id).OrderByDescending(b => b.CreatedAt).FirstOrDefault();
        var myBooking = mine is null ? null : (await bookingViews.DescribeAsync(me.Id, [mine], [trip], ct))[0];
        var canBook = trip.TravelerId != me.Id && trip.IsBookable(Trip.Today(clock.GetUtcNow())) && trip.RemainingKg >= VoyageRules.MinBookingKg
                      && mine is not { IsActive: true };
        return new TripDetailDto(card, trip.DropOffZones, trip.Notes, score.Deliveries, myBooking, canBook,
            trip.TravelerId == me.Id ? trip.HiddenReason : TripHiddenReason.None, trip.CreatedAt);
    }
}
