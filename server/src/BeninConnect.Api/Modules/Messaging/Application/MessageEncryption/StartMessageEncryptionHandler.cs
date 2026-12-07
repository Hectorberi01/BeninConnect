using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;

namespace BeninConnect.Modules.Messaging.Application;

public sealed class StartMessageEncryptionHandler(IMessageEncryptionJob job, IAdminSession admin, MessageEncryptionSupport support) : IRequestHandler<StartMessageEncryptionCommand, MessageEncryptionStatusDto>
{
    public async Task<MessageEncryptionStatusDto> Handle(StartMessageEncryptionCommand request, CancellationToken ct)
    {
        var who = await support.EnsureRoleAsync(ct);
        if (!job.TryStart(who.DisplayName))
        {
            throw new ConflictException("Le chiffrement des messages est déjà en cours.");
        }

        await admin.LogAsync("Chiffrement des messages existants lancé", "Messaging", null, "Tâche de fond", ct);
        return await job.StatusAsync(ct);
    }
}
