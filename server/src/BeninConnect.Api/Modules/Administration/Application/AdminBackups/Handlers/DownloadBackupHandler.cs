using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Administration.Application;

public sealed class DownloadBackupHandler(IBackupStore store, AdminSession admin) : IRequestHandler<DownloadBackupQuery, BackupDownload>
{
    public async Task<BackupDownload> Handle(DownloadBackupQuery request, CancellationToken ct)
    {
        var file = store.Open(request.Kind, request.Name) ?? throw new NotFoundException("Sauvegarde");
        await admin.LogAsync("Sauvegarde téléchargée", "Backup", null, $"{request.Kind}/{request.Name}", ct);
        return file;
    }
}
