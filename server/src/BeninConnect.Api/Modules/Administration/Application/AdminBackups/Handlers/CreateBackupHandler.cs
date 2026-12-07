using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Administration.Application;

public sealed class CreateBackupHandler(IBackupStore store, IBackupMirror mirror, AdminSession admin) : IRequestHandler<CreateBackupCommand, BackupFileDto>
{
    public async Task<BackupFileDto> Handle(CreateBackupCommand request, CancellationToken ct)
    {
        var file = await store.CreateAsync(ct);
        await admin.LogAsync("Sauvegarde créée", "Backup", null, $"{file.Name} ({file.Size} octets)", ct);
        if (mirror.Enabled)
        {
            // Copie distante aussitôt, sans faire attendre la console (erreur visible dans l'état de la copie)
            _ = Task.Run(async () =>
            {
                try
                {
                    await mirror.SyncAsync(CancellationToken.None);
                }
                catch (InfrastructureException)
                {
                    // déjà journalisé par BackupMirror
                }
            }, CancellationToken.None);
        }

        return file;
    }
}
