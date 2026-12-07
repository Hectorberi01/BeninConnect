using BeninConnect.Shared.Application;
using BeninConnect.Modules.Administration.Application.AdminSessions;
using BeninConnect.Modules.Administration.Application.Dtos;
using BeninConnect.Modules.Administration.Application.Queries;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Administration.Application.AdminBackups.Handlers;

public sealed class DownloadBackupHandler(IBackupStore store, AdminSession admin) : IRequestHandler<DownloadBackupQuery, BackupDownload>
{
    public async Task<BackupDownload> Handle(DownloadBackupQuery request, CancellationToken ct)
    {
        var file = store.Open(request.Kind, request.Name) ?? throw new NotFoundException("Sauvegarde");
        await admin.LogAsync("Sauvegarde téléchargée", "Backup", null, $"{request.Kind}/{request.Name}", ct);
        return file;
    }
}
