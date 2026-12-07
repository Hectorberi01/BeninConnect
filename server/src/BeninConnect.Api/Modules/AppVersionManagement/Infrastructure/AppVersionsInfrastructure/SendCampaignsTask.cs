using BeninConnect.Modules.AppVersionManagement.Application;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.ScheduledTasks;

namespace BeninConnect.Modules.AppVersionManagement.Infrastructure.AppVersionsInfrastructure;

/// <summary>Envoi des relances validées par un administrateur, par lots.</summary>
public sealed class SendCampaignsTask(CampaignSender sender) : IScheduledTask
{
    public bool Enabled => true;

    public async Task<string> RunAsync(ScheduledTaskRun run, CancellationToken ct)
    {
        var (sent, skipped, failed, rounds) = (0, 0, 0, 0);
        // Plusieurs lots par exécution, sans dépasser quelques minutes
        while (rounds++ < 20 && await sender.SendNextBatchAsync(ct) is { } batch)
        {
            (sent, skipped, failed) = (sent + batch.Sent, skipped + batch.Skipped, failed + batch.Failed);
        }

        return rounds == 1 ? "Aucune relance validée à envoyer." : $"{sent} relancé(s), {skipped} déjà à jour, {failed} en échec.";
    }
}
