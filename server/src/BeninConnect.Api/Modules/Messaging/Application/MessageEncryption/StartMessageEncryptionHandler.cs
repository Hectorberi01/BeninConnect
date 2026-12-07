using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using BeninConnect.Modules.Messaging.Application.Commands;
using BeninConnect.Modules.Messaging.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Messaging.Application.MessageEncryption;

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
