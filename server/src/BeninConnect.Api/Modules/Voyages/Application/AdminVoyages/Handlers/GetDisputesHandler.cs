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

public sealed class GetDisputesHandler(IVoyagesDb db, AdminVoyageViews adminViews) : IRequestHandler<GetDisputesQuery, PagedResult<AdminBookingDto>>
{
    public async Task<PagedResult<AdminBookingDto>> Handle(GetDisputesQuery q, CancellationToken ct)
    {
        var (skip, take) = Text.Page(q.Skip, q.Take);
        var query = q.Resolved
            ? db.Bookings.AsNoTracking().Where(b => b.ResolvedAt != null)
            : db.Bookings.AsNoTracking().Where(b => b.Status == BookingStatus.Disputed);
        var total = await query.CountAsync(ct);
        var page = await (q.Resolved ? query.OrderByDescending(b => b.ResolvedAt) : query.OrderBy(b => b.DisputedAt)).Skip(skip).Take(take).ToListAsync(ct);
        return new PagedResult<AdminBookingDto>(await adminViews.BookingsAsync(page, ct), total, skip);
    }
}
