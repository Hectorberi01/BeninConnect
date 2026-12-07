using BeninConnect.Modules.Administration.Application;
using BeninConnect.Modules.Administration.Application.AdminBackups;
using BeninConnect.Modules.Administration.Application.Dtos;

namespace BeninConnect.Modules.Administration.Infrastructure;

/// <summary>Copie distante non configurée.</summary>
public sealed class DisabledOffsiteStore : IOffsiteBackupStore
{
    public Task<IReadOnlyList<RemoteObject>> ListAsync(CancellationToken ct) => Task.FromResult<IReadOnlyList<RemoteObject>>([]);

    public Task UploadAsync(string key, string path, CancellationToken ct) => throw new InvalidOperationException("Copie distante désactivée.");

    public Task DeleteAsync(string key, CancellationToken ct) => Task.CompletedTask;

    public Task<Stream?> OpenAsync(string key, CancellationToken ct) => Task.FromResult<Stream?>(null);
}
