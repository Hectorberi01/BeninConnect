using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Voyages.Application.Abstractions;
using BeninConnect.Modules.Voyages.Application.Commands;
using BeninConnect.Modules.Voyages.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Voyages.Application.AdminVoyages.Handlers;

public sealed class CloseVoyageReportHandler(IVoyagesDb db, IAdminSession admin, AdminVoyageViews adminViews) : IRequestHandler<CloseVoyageReportCommand, AdminVoyageReportDto>
{
    public async Task<AdminVoyageReportDto> Handle(CloseVoyageReportCommand c, CancellationToken ct)
    {
        var report = await db.Reports.FirstOrDefaultAsync(r => r.Id == c.Id, ct) ?? throw new NotFoundException("Signalement");
        report.Close(string.IsNullOrWhiteSpace(c.Decision) ? "Classé sans suite" : c.Decision.Trim());
        await db.SaveChangesAsync(ct);
        await admin.LogAsync("Signalement de voyage traité", "TripReport", report.Id, report.Decision ?? "", ct);
        return (await adminViews.ReportsAsync([report], ct))[0];
    }
}
