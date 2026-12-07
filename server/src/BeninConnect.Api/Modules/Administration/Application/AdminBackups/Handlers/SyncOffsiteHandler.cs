using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using BeninConnect.Modules.Administration.Application.AdminSessions;
using BeninConnect.Modules.Administration.Application.Commands;
using BeninConnect.Modules.Administration.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Administration.Application.AdminBackups.Handlers;

public sealed class SyncOffsiteHandler(IBackupMirror mirror, AdminSession admin) : IRequestHandler<SyncOffsiteCommand, MirrorResultDto>
{
    public async Task<MirrorResultDto> Handle(SyncOffsiteCommand request, CancellationToken ct)
    {
        if (!mirror.Enabled)
        {
            throw new DomainException("Copie distante non configurée (Backups:Offsite:Bucket).");
        }

        var result = await mirror.SyncAsync(ct);
        await admin.LogAsync("Sauvegardes copiées hors du serveur", "Backup", null, $"{result.Uploaded} envoyée(s), {result.Deleted} supprimée(s)", ct);
        return result;
    }
}
