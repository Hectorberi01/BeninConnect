using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Moderation.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using BeninConnect.Modules.Moderation.Application.Targets;
using BeninConnect.Modules.Moderation.Domain.Reports;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Moderation.Application.AdminReports;

/// <summary>Effets d'une décision de modération, délégués à la capacité de la cible (refus si elle ne l'a pas).</summary>
public sealed class ReportActions(ReportTargets targets, IMemberAdministration memberAdmin)
{
    /// <summary>Applique la décision ; renvoie le résumé noté dans la résolution.</summary>
    public async Task<string> ApplyAsync(Report report, ReportDecision decision, string note, CancellationToken ct) => decision switch
    {
        ReportDecision.Dismiss => "Classé sans suite",
        ReportDecision.Hide => await HideAsync(report, note, ct),
        ReportDecision.Delete => await DeleteAsync(report, ct),
        ReportDecision.Suspend => await SuspendAsync(report, note, ct),
        _ => throw new DomainException("Décision inconnue.")
    };

    public Task<string> HideAsync(Report report, string note, CancellationToken ct) =>
        targets.Hideable(report.TargetType).HideAsync(report.TargetId, Reason(report, note), ct);

    public Task<string> DeleteAsync(Report report, CancellationToken ct) => targets.Deletable(report.TargetType).DeleteAsync(report.TargetId, ct);

    public async Task<string> SuspendAsync(Report report, string note, CancellationToken ct)
    {
        var userId = await targets.Suspendable(report.TargetType).MemberToSuspendAsync(report.TargetId, ct);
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
