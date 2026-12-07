using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Voyages.Application.Abstractions;
using BeninConnect.Modules.Voyages.Application.Dtos;
using BeninConnect.Modules.Voyages.Application.Queries;
using BeninConnect.Modules.Voyages.Domain.Enums;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Voyages.Application.AdminVoyages.Handlers;

public sealed class GetVoyagesOverviewHandler(IVoyagesDb db, TimeProvider clock) : IRequestHandler<GetVoyagesOverviewQuery, VoyagesOverviewDto>
{
    public async Task<VoyagesOverviewDto> Handle(GetVoyagesOverviewQuery q, CancellationToken ct)
    {
        var now = clock.GetUtcNow();
        var today = Trip.Today(now);
        var routes = await db.Trips.AsNoTracking().Where(t => t.CreatedAt > now.AddDays(-90))
            .GroupBy(t => new { t.FromCity, t.ToCity }).Select(g => new { g.Key.FromCity, g.Key.ToCity, Count = g.Count() }).ToListAsync(ct);
        return new VoyagesOverviewDto(
            await db.Trips.CountAsync(t => t.Status == TripStatus.Open, ct),
            await db.Trips.CountAsync(t => (t.Status == TripStatus.Open || t.Status == TripStatus.Full) && t.DepartureDate >= today, ct),
            await db.Bookings.CountAsync(b => b.Status == BookingStatus.Pending, ct),
            await db.Bookings.CountAsync(b => b.Status == BookingStatus.Accepted, ct),
            await db.Bookings.CountAsync(b => b.Status == BookingStatus.Delivered, ct),
            await db.Bookings.CountAsync(b => b.Status == BookingStatus.Disputed, ct),
            await db.Reports.CountAsync(r => !r.Handled, ct),
            await db.Trips.CountAsync(t => t.HiddenReason != TripHiddenReason.None, ct),
            await db.Bookings.CountAsync(b => b.Status == BookingStatus.Delivered && b.DeliveredAt > now.AddDays(-30), ct),
            routes.OrderByDescending(r => r.Count).Take(8).Select(r => new LabelCount($"{r.FromCity} → {r.ToCity}", r.Count)).ToList());
    }
}
