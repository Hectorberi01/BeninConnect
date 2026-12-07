using BeninConnect.Modules.Administration.Application.Dtos;

namespace BeninConnect.Modules.Administration.Application.AdminBackups;

/// <summary>Copie des sauvegardes vers le stockage distant (manuelle ou périodique).</summary>
public interface IBackupMirror
{
    bool Enabled { get; }

    Task<OffsiteStatusDto> GetStatusAsync(IReadOnlyCollection<BackupFileDto> local, CancellationToken ct);

    Task<MirrorResultDto> SyncAsync(CancellationToken ct);

    Task<Stream?> OpenAsync(string kind, string name, CancellationToken ct);
}
