using BeninConnect.Shared.Application;
using BeninConnect.Modules.Administration.Application.AdminSessions;
using BeninConnect.Modules.Administration.Application.Commands;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Administration.Application.AdminBackups.Handlers;

public sealed class DeleteBackupHandler(IBackupStore store, AdminSession admin) : IRequestHandler<DeleteBackupCommand, bool>
{
    public async Task<bool> Handle(DeleteBackupCommand request, CancellationToken ct)
    {
        if (!store.DeleteManual(request.Name))
        {
            throw new NotFoundException("Sauvegarde");
        }

        await admin.LogAsync("Sauvegarde supprimée", "Backup", null, request.Name, ct);
        return true;
    }
}
