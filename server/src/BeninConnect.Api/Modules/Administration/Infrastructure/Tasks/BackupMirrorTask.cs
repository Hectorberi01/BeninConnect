using BeninConnect.Modules.Administration.Application;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Administration.Application.AdminBackups;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.ScheduledTasks;

namespace BeninConnect.Modules.Administration.Infrastructure.Tasks;

/// <summary>Copie des sauvegardes hors du serveur (S3 / R2), si Backups:Offsite est configuré.</summary>
public sealed class BackupMirrorTask(IBackupMirror mirror) : IScheduledTask
{
    public bool Enabled => mirror.Enabled;

    public async Task<string> RunAsync(ScheduledTaskRun run, CancellationToken ct)
    {
        var result = await mirror.SyncAsync(ct);
        return $"{result.Uploaded} envoyé(s), {result.Deleted} supprimé(s), {result.Remote} copie(s) distante(s).";
    }
}
