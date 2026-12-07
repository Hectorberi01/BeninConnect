using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Moderation.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Moderation.Application.Commands;
using BeninConnect.Modules.Moderation.Application.Dtos;
using BeninConnect.Modules.Moderation.Domain.Reports;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Moderation.Application.AdminReports;

public sealed class ResolveReportHandler(IModerationDb db, IAdminSession admin, TimeProvider clock, ReportActions reportActions, AdminReportViews reportViews) : IRequestHandler<ResolveReportCommand, AdminReportDto>
{
    public async Task<AdminReportDto> Handle(ResolveReportCommand request, CancellationToken ct)
    {
        var report = await db.Reports.FirstOrDefaultAsync(r => r.Id == request.Id, ct) ?? throw new NotFoundException("Signalement");
        report.EnsureOpen(); // avant tout effet dans un autre module

        var note = request.Note?.Trim() ?? string.Empty;
        var now = clock.GetUtcNow();
        var me = await admin.GetAsync(ct);
        var summary = await reportActions.ApplyAsync(report, request.Decision, note, ct);

        var resolution = note.Length > 0 ? $"{summary} — {note}" : summary;

        // Les autres signalements ouverts sur la même cible sont clos avec la même décision.
        var siblings = await db.Reports
            .Where(r => r.TargetType == report.TargetType && r.TargetId == report.TargetId && r.Status == ReportStatus.Open)
            .ToListAsync(ct);
        foreach (var r in siblings)
        {
            r.Resolve(request.Decision, me.Id, resolution, now);
        }

        await db.SaveChangesAsync(ct);
        await admin.LogAsync($"Signalement traité : {summary}", report.TargetType.ToString(), report.TargetId,
            $"{siblings.Count} signalement(s) clos. {note}".Trim(), ct);
        return (await reportViews.DescribeAsync([report], ct))[0];
    }
}
