using BeninConnect.Modules.AppVersionManagement.Application;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.ScheduledTasks;

namespace BeninConnect.Modules.AppVersionManagement.Infrastructure.AppVersionsInfrastructure;

/// <summary>Détection quotidienne des membres à relancer : prépare une relance à valider dans la console.</summary>
public sealed class DetectOutdatedTask(OutdatedDetector detector) : IScheduledTask
{
    public bool Enabled => true;

    public async Task<string> RunAsync(ScheduledTaskRun run, CancellationToken ct)
    {
        var (campaign, forgotten) = await detector.RunAsync(ct);
        var result = campaign is null
            ? "Aucun membre à relancer."
            : $"{campaign.RecipientCount} membre(s) à relancer ({campaign.RequiredCount} mise(s) à jour obligatoire(s)), en attente de validation.";
        return forgotten > 0 ? $"{result} {forgotten} installation(s) inactive(s) supprimée(s)." : result;
    }
}
