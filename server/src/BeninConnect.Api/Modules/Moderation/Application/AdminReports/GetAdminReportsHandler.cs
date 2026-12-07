using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Moderation.Application;

public sealed class GetAdminReportsHandler(IModerationDb db, AdminReportViews reportViews) : IRequestHandler<GetAdminReportsQuery, PagedResult<AdminReportDto>>
{
    public async Task<PagedResult<AdminReportDto>> Handle(GetAdminReportsQuery request, CancellationToken ct)
    {
        var (skip, take) = Text.Page(request.Skip, request.Take);
        var reports = db.Reports.AsNoTracking();
        if (request.Status is { } status)
        {
            reports = reports.Where(r => r.Status == status);
        }

        var total = await reports.CountAsync(ct);
        var page = await reports.OrderByDescending(r => r.CreatedAt).Skip(skip).Take(take).ToListAsync(ct);
        return new PagedResult<AdminReportDto>(await reportViews.DescribeAsync(page, ct), total, skip);
    }
}
