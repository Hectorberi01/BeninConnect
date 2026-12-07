using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Administration.Application;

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
