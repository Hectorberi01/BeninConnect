using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Voyages.Application;

public sealed class GetAdminVoyageReportsHandler(IVoyagesDb db, AdminVoyageViews adminViews) : IRequestHandler<GetAdminVoyageReportsQuery, PagedResult<AdminVoyageReportDto>>
{
    public async Task<PagedResult<AdminVoyageReportDto>> Handle(GetAdminVoyageReportsQuery q, CancellationToken ct)
    {
        var (skip, take) = Text.Page(q.Skip, q.Take);
        var query = db.Reports.AsNoTracking().Where(r => r.Handled == q.Handled);
        var total = await query.CountAsync(ct);
        var page = await (q.Handled ? query.OrderByDescending(r => r.CreatedAt) : query.OrderBy(r => r.CreatedAt)).Skip(skip).Take(take).ToListAsync(ct);
        return new PagedResult<AdminVoyageReportDto>(await adminViews.ReportsAsync(page, ct), total, skip);
    }
}
