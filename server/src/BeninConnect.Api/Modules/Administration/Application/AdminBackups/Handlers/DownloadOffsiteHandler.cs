using BeninConnect.Shared.Application;
using BeninConnect.Modules.Administration.Application.AdminSessions;
using BeninConnect.Modules.Administration.Application.Dtos;
using BeninConnect.Modules.Administration.Application.Queries;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Administration.Application.AdminBackups.Handlers;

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
