using BeninConnect.Modules.Administration.Application;
using BeninConnect.Shared.Application;
using Microsoft.Extensions.Logging;
using BeninConnect.Modules.Administration.Application.AdminBackups;
using BeninConnect.Modules.Administration.Application.Dtos;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.ScheduledTasks;

namespace BeninConnect.Modules.Administration.Infrastructure.Tasks;

/// <summary>
/// Sauvegarde quotidienne de la base, après DailyAtUtc et une fois par jour ; vérifiée régulièrement, donc rattrapée
/// si l'API démarre après l'heure prévue. Puis copie hors du serveur si elle est configurée. Manuelle : faite tout de suite.
/// </summary>
public sealed class DailyBackupTask(
    IBackupStore store, IBackupMirror mirror, BackupSettings settings, BackupScheduleState state, TimeProvider clock, ILogger<DailyBackupTask> logger)
    : IScheduledTask
{
    public bool Enabled => settings.Automatic;

    public async Task<string> RunAsync(ScheduledTaskRun run, CancellationToken ct)
    {
        var now = clock.GetUtcNow();
        if (!run.Manual)
        {
            if (TimeOnly.FromDateTime(now.UtcDateTime) < settings.DailyAtUtc)
            {
                return $"Rien à faire avant {settings.DailyAtUtc:HH\\:mm} UTC.";
            }

            if (store.HasDailyBackup(DateOnly.FromDateTime(now.UtcDateTime)))
            {
                return "Sauvegarde du jour déjà faite.";
            }

            // Après un échec, nouvel essai au plus tôt une heure plus tard
            if (state.LastError is not null && state.LastRunAt > now.AddHours(-1))
            {
                return "Nouvel essai dans moins d'une heure (échec précédent).";
            }
        }

        BackupFileDto file;
        try
        {
            file = await store.CreateScheduledAsync(ct);
            state.LastRunAt = clock.GetUtcNow();
            state.LastError = null;
        }
        catch (Exception e) when (e is not OperationCanceledException)
        {
            state.LastRunAt = clock.GetUtcNow();
            state.LastError = e.Message;
            throw;
        }

        var summary = $"{file.Name} ({file.Size / 1024} Ko)";
        if (mirror.Enabled)
        {
            try
            {
                var copy = await mirror.SyncAsync(ct);
                summary += $", {copy.Uploaded} fichier(s) copié(s) hors du serveur";
            }
            catch (InfrastructureException e)
            {
                logger.LogWarning("Copie distante après la sauvegarde quotidienne reportée : {Message}", e.Message);
                summary += ", copie distante reportée";
            }
        }

        return summary;
    }
}
