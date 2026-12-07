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

public sealed class GetVoyageStatsHandler(IVoyagesDb db, IMemberRelations memberRelations, ICurrentUser me, TimeProvider clock, TripViews tripViews, TravelerScores travelerScores) : IRequestHandler<GetVoyageStatsQuery, VoyageStatsDto>
{
    public async Task<VoyageStatsDto> Handle(GetVoyageStatsQuery q, CancellationToken ct)
    {
        if ((await memberRelations.GetBlockedRelationsAsync(me.Id, ct)).Contains(q.UserId))
        {
            throw new NotFoundException("Membre");
        }

        var score = (await travelerScores.ScoresAsync([q.UserId], ct))[q.UserId];
        var shipments = await db.Bookings.CountAsync(b => b.SenderId == q.UserId && b.Status == BookingStatus.Delivered, ct);
        var today = Trip.Today(clock.GetUtcNow());
        var upcoming = await db.Trips.AsNoTracking().Include(t => t.Bookings)
            .Where(t => t.TravelerId == q.UserId && t.Status == TripStatus.Open && t.HiddenReason == TripHiddenReason.None && t.DepartureDate >= today)
            .OrderBy(t => t.DepartureDate).Take(5).ToListAsync(ct);
        return new VoyageStatsDto(score.Deliveries, shipments, score.RatingAverage, score.RatingCount, score.Trusted, await tripViews.CardsAsync(upcoming, ct));
    }
}
