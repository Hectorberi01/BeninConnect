using BeninConnect.Modules.Administration.Application.Dtos;

namespace BeninConnect.Modules.Administration.Application.AdminBackups;

/// <summary>Stockage distant des sauvegardes (S3, R2…). Clés relatives au préfixe configuré.</summary>
public interface IOffsiteBackupStore
{
    Task<IReadOnlyList<RemoteObject>> ListAsync(CancellationToken ct);

    Task UploadAsync(string key, string path, CancellationToken ct);

    Task DeleteAsync(string key, CancellationToken ct);

    Task<Stream?> OpenAsync(string key, CancellationToken ct);
}
