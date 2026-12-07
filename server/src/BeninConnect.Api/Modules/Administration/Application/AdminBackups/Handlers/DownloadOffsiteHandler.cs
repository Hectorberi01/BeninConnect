using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Administration.Application;

public sealed class DownloadOffsiteHandler(IBackupMirror mirror, AdminSession admin) : IRequestHandler<DownloadOffsiteQuery, BackupDownload>
{
    public async Task<BackupDownload> Handle(DownloadOffsiteQuery request, CancellationToken ct)
    {
        BackupNames.EnsureValid(request.Kind, request.Name);
        var stream = await mirror.OpenAsync(request.Kind, request.Name, ct) ?? throw new NotFoundException("Copie distante");
        await admin.LogAsync("Copie distante téléchargée", "Backup", null, $"{request.Kind}/{request.Name}", ct);
        return new BackupDownload(stream, request.Name, "application/gzip");
    }
}
