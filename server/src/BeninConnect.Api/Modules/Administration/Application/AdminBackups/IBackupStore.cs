using BeninConnect.Modules.Administration.Application.Dtos;

namespace BeninConnect.Modules.Administration.Application.AdminBackups;

public interface IBackupStore
{
    Task<BackupOverviewDto> GetOverviewAsync(CancellationToken ct);

    /// <summary>Sauvegarde immédiate de la base (pg_dump) dans manual/.</summary>
    Task<BackupFileDto> CreateAsync(CancellationToken ct);

    BackupDownload? Open(string kind, string name);

    /// <summary>Seules les sauvegardes manuelles sont supprimables (la rotation automatique gère les autres).</summary>
    bool DeleteManual(string name);

    /// <summary>Sauvegarde quotidienne de la base : daily/, copie dans weekly/ et monthly/, puis rotation.</summary>
    Task<BackupFileDto> CreateScheduledAsync(CancellationToken ct);

    bool HasDailyBackup(DateOnly day);
}
