using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Moderation.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Moderation.Application.Dtos;
using BeninConnect.Modules.Moderation.Application.Targets;
using BeninConnect.Modules.Moderation.Domain.Reports;
using BeninConnect.Shared.Application.Common;

namespace BeninConnect.Modules.Moderation.Application.AdminReports;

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
