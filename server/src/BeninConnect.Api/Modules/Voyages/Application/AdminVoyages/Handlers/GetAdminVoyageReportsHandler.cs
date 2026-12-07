using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Voyages.Application.Abstractions;
using BeninConnect.Modules.Voyages.Application.Dtos;
using BeninConnect.Modules.Voyages.Application.Queries;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Voyages.Application.AdminVoyages.Handlers;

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
