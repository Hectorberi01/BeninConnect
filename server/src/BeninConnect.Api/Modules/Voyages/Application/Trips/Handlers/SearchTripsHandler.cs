using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Voyages.Application.Abstractions;
using BeninConnect.Modules.Voyages.Application.Queries;
using BeninConnect.Modules.Voyages.Domain.Enums;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Voyages.Application.Trips.Handlers;

public sealed class SearchTripsHandler(IVoyagesDb db, IMemberRelations memberRelations, ICurrentUser me, TimeProvider clock, TripViews tripViews) : IRequestHandler<SearchTripsQuery, TripPageDto>
{
    public async Task<TripPageDto> Handle(SearchTripsQuery q, CancellationToken ct)
    {
        var today = Trip.Today(clock.GetUtcNow());
        var blocked = await memberRelations.GetBlockedRelationsAsync(me.Id, ct);
        var query = db.Trips.AsNoTracking().Where(t => t.Status == TripStatus.Open && t.HiddenReason == TripHiddenReason.None && t.DepartureDate >= today);
        if (!string.IsNullOrWhiteSpace(q.From))
        {
            var from = VoyageRules.Country(q.From, "Départ");
            query = query.Where(t => t.FromCountry == from);
        }

        if (!string.IsNullOrWhiteSpace(q.To))
        {
            var to = VoyageRules.Country(q.To, "Arrivée");
            query = query.Where(t => t.ToCountry == to);
        }

        if (!string.IsNullOrWhiteSpace(q.FromCity))
        {
            var key = VoyageRules.CityKey(q.FromCity);
            query = query.Where(t => t.FromCityKey == key);
        }

        if (!string.IsNullOrWhiteSpace(q.ToCity))
        {
            var key = VoyageRules.CityKey(q.ToCity);
            query = query.Where(t => t.ToCityKey == key);
        }

        if (q.After is { } after)
        {
            query = query.Where(t => t.DepartureDate >= after);
        }

        if (q.Before is { } before)
        {
            query = query.Where(t => t.DepartureDate <= before);
        }

        if (blocked.Count > 0)
        {
            var ids = blocked.ToList();
            query = query.Where(t => !ids.Contains(t.TravelerId));
        }

        // Catégorie et kilos restants : filtrés en mémoire (collection et somme des réservations)
        var candidates = await query.Include(t => t.Bookings).OrderBy(t => t.DepartureDate).ThenBy(t => t.CreatedAt).Take(500).ToListAsync(ct);
        var filtered = candidates.Where(t => (q.Category is null || t.AcceptedCategories.Contains(q.Category.Value)) && t.RemainingKg >= (q.MinKg ?? 0.1m))
            .ToList();
        var offset = Cursor.Decode(q.Cursor);
        var take = Math.Clamp(q.Take, 1, 50);
        var page = filtered.Skip(offset).Take(take).ToList();
        var next = offset + page.Count < filtered.Count ? Cursor.Encode(offset + page.Count) : null;
        return new TripPageDto(await tripViews.CardsAsync(page, ct), next, filtered.Count);
    }
}
