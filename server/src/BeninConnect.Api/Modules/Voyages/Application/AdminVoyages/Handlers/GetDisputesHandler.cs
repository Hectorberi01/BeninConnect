using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Voyages.Application;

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
