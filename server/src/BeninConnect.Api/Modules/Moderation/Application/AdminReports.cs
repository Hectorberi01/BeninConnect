using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Moderation.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Moderation.Application;

public sealed record AdminReportDto(
    Guid Id, ReportTargetType TargetType, Guid TargetId, string TargetPreview, string? TargetAuthorName, Guid? PostId, bool TargetExists,
    ReportReason Reason, string Details, string ReporterName, ReportStatus Status, DateTimeOffset CreatedAt, DateTimeOffset? ClosedAt,
    string Resolution, int SameTargetOpenCount);

public sealed record GetAdminReportsQuery(ReportStatus? Status, int Skip = 0, int Take = 25) : IQuery<PagedResult<AdminReportDto>>;

/// <summary>Decision : dismiss (classer), hide (masquer la publication), delete (supprimer le contenu), suspend (suspendre l'auteur ou le membre).</summary>
public sealed record ResolveReportCommand(Guid Id, string Decision, string? Note) : ICommand<AdminReportDto>;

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

public sealed class ResolveReportHandler(IModerationDb db, IAdminSession admin, TimeProvider clock, ReportActions reportActions, AdminReportViews reportViews) : IRequestHandler<ResolveReportCommand, AdminReportDto>
{
    public async Task<AdminReportDto> Handle(ResolveReportCommand request, CancellationToken ct)
    {
        var report = await db.Reports.FirstOrDefaultAsync(r => r.Id == request.Id, ct) ?? throw new NotFoundException("Signalement");
        if (report.Status != ReportStatus.Open)
        {
            throw new DomainException("Ce signalement est déjà traité.");
        }

        var note = request.Note?.Trim() ?? string.Empty;
        var now = clock.GetUtcNow();
        var me = await admin.GetAsync(ct);

        var (status, summary) = request.Decision switch
        {
            "dismiss" => (ReportStatus.Dismissed, "Classé sans suite"),
            "hide" => (ReportStatus.Resolved, await reportActions.HideAsync(report, note, ct)),
            "delete" => (ReportStatus.Resolved, await reportActions.DeleteAsync(report, ct)),
            "suspend" => (ReportStatus.Resolved, await reportActions.SuspendAsync(report, note, ct)),
            _ => throw new DomainException("Décision inconnue.")
        };

        var resolution = note.Length > 0 ? $"{summary} — {note}" : summary;

        // Les autres signalements ouverts sur la même cible sont clos avec la même décision.
        var siblings = await db.Reports
            .Where(r => r.TargetType == report.TargetType && r.TargetId == report.TargetId && r.Status == ReportStatus.Open)
            .ToListAsync(ct);
        foreach (var r in siblings)
        {
            r.Close(status, me.Id, resolution, now);
        }

        await db.SaveChangesAsync(ct);
        await admin.LogAsync($"Signalement traité : {summary}", report.TargetType.ToString(), report.TargetId,
            $"{siblings.Count} signalement(s) clos. {note}".Trim(), ct);
        return (await reportViews.DescribeAsync([report], ct))[0];
    }
}

/// <summary>Effets d'une décision de modération, délégués à la stratégie de la cible.</summary>
public sealed class ReportActions(ReportTargets targets, IMemberAdministration memberAdmin)
{
    public Task<string> HideAsync(Report report, string note, CancellationToken ct) =>
        targets.For(report.TargetType).HideAsync(report.TargetId, Reason(report, note), ct);

    public Task<string> DeleteAsync(Report report, CancellationToken ct) => targets.For(report.TargetType).DeleteAsync(report.TargetId, ct);

    public async Task<string> SuspendAsync(Report report, string note, CancellationToken ct)
    {
        var userId = await targets.For(report.TargetType).MemberToSuspendAsync(report.TargetId, ct);
        var name = await memberAdmin.SuspendAsync(userId ?? throw new NotFoundException("Membre"), Reason(report, note), ct);
        return $"Membre suspendu ({name})";
    }

    private static string Reason(Report report, string note) => note.Length > 0 ? note : $"Signalement : {Label(report.Reason)}";

    public static string Label(ReportReason reason) => reason switch
    {
        ReportReason.Spam => "spam",
        ReportReason.Harassment => "harcèlement",
        ReportReason.Inappropriate => "contenu inapproprié",
        ReportReason.FalseInformation => "fausse information",
        _ => "autre motif"
    };
}

/// <summary>Signalements vus par la console : aperçu de la cible, auteur, signalements ouverts.</summary>
public sealed class AdminReportViews(IModerationDb db, ReportTargets targets, IMemberDirectory memberDirectory)
{
    /// <summary>Aperçus chargés par lots (une requête par type de cible présent), jamais un par signalement.</summary>
    public async Task<List<AdminReportDto>> DescribeAsync(List<Report> reports, CancellationToken ct)
    {
        var previews = new Dictionary<(ReportTargetType, Guid), TargetPreview>();
        foreach (var group in reports.GroupBy(r => r.TargetType))
        {
            var ids = group.Select(r => r.TargetId).Distinct().ToList();
            foreach (var (id, preview) in await targets.For(group.Key).PreviewsAsync(ids, ct))
            {
                previews[(group.Key, id)] = preview;
            }
        }

        var userIds = reports.Select(r => r.ReporterId).Concat(previews.Values.Where(p => p.AuthorId is not null).Select(p => p.AuthorId!.Value));
        var names = await memberDirectory.GetNamesAsync(userIds, ct);

        var targetIds = reports.Select(r => r.TargetId).Distinct().ToList();
        var openByTarget = await db.Reports.AsNoTracking().Where(r => targetIds.Contains(r.TargetId) && r.Status == ReportStatus.Open)
            .GroupBy(r => r.TargetId).Select(g => new { g.Key, Count = g.Count() }).ToDictionaryAsync(x => x.Key, x => x.Count, ct);

        return reports.Select(r =>
        {
            var found = previews.TryGetValue((r.TargetType, r.TargetId), out var p);
            var author = found && p!.AuthorId is { } authorId ? names.GetValueOrDefault(authorId) : null;
            return new AdminReportDto(r.Id, r.TargetType, r.TargetId, found ? p!.Text : "Contenu supprimé", author, found ? p!.PostId : null, found,
                r.Reason, r.Details, names.GetValueOrDefault(r.ReporterId) ?? "Membre supprimé", r.Status, r.CreatedAt, r.ClosedAt, r.Resolution,
                openByTarget.GetValueOrDefault(r.TargetId));
        }).ToList();
    }
}
