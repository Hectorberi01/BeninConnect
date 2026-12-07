using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Modules.Services.Application.Admin.AdminServicesSupport;
using BeninConnect.Modules.Services.Application.Commands;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Services.Application.Admin;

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
