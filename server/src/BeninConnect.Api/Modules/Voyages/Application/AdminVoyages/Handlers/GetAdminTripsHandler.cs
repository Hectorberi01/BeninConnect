using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Voyages.Application.Abstractions;
using BeninConnect.Modules.Voyages.Application.Dtos;
using BeninConnect.Modules.Voyages.Application.Queries;
using BeninConnect.Modules.Voyages.Domain.Enums;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Voyages.Application.AdminVoyages.Handlers;

public sealed class GetAdminTripsHandler(IVoyagesDb db, TimeProvider clock, AdminVoyageViews adminViews) : IRequestHandler<GetAdminTripsQuery, PagedResult<AdminTripDto>>
{
    public async Task<PagedResult<AdminTripDto>> Handle(GetAdminTripsQuery q, CancellationToken ct)
    {
        var (skip, take) = Text.Page(q.Skip, q.Take);
        var today = Trip.Today(clock.GetUtcNow());
        var query = db.Trips.AsNoTracking();
        query = q.View switch
        {
            AdminTripView.Upcoming => query.Where(t => (t.Status == TripStatus.Open || t.Status == TripStatus.Full) && t.DepartureDate >= today),
            AdminTripView.Hidden => query.Where(t => t.HiddenReason != TripHiddenReason.None),
            AdminTripView.Reported => query.Where(t => t.ReportCount > 0),
            _ => query
        };
        if (Text.Like(q.Q) is { } search)
        {
            var key = VoyageRules.CityKey(search);
            query = query.Where(t => t.FromCityKey.Contains(key) || t.ToCityKey.Contains(key));
        }

        var total = await query.CountAsync(ct);
        var page = await query.Include(t => t.Bookings).OrderByDescending(t => t.CreatedAt).Skip(skip).Take(take).ToListAsync(ct);
        return new PagedResult<AdminTripDto>(await adminViews.TripsAsync(page, ct), total, skip);
    }
}
