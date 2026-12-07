using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Services.Application;

// Console des services : signalements.
public sealed class GetAdminServiceReportsHandler(IServicesDb db, AdminServicesReader reader) : IRequestHandler<GetAdminServiceReportsQuery, PagedResult<AdminReportDto>>
{
    public async Task<PagedResult<AdminReportDto>> Handle(GetAdminServiceReportsQuery request, CancellationToken ct)
    {
        var (skip, take) = Text.Page(request.Skip, request.Take);
        var query = db.Reports.AsNoTracking().Where(r => r.Handled == request.Handled);
        var total = await query.CountAsync(ct);
        var page = await (request.Handled ? query.OrderByDescending(r => r.CreatedAt) : query.OrderBy(r => r.CreatedAt)).Skip(skip).Take(take).ToListAsync(ct);
        return new PagedResult<AdminReportDto>(await reader.ReportsAsync(page, ct), total, skip);
    }
}
