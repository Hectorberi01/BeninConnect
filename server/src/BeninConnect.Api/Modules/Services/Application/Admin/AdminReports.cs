using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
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

public sealed class CloseServiceReportHandler(IServicesDb db, IAdminSession admin, AdminServicesReader reader) : IRequestHandler<CloseServiceReportCommand, AdminReportDto>
{
    public async Task<AdminReportDto> Handle(CloseServiceReportCommand request, CancellationToken ct)
    {
        var report = await db.Reports.FirstOrDefaultAsync(r => r.Id == request.Id, ct) ?? throw new NotFoundException("Signalement");
        report.Close(string.IsNullOrWhiteSpace(request.Decision) ? "Classé sans suite" : request.Decision);
        await db.SaveChangesAsync(ct);
        await admin.LogAsync("Signalement de service traité", "ServiceReport", report.Id, report.Decision ?? "", ct);
        return (await reader.ReportsAsync([report], ct))[0];
    }
}
