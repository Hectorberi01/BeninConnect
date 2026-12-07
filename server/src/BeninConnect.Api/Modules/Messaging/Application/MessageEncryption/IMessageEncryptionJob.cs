using BeninConnect.Modules.Messaging.Application.Dtos;

namespace BeninConnect.Modules.Messaging.Application.MessageEncryption;

/// <summary>Tâche de fond : chiffre les messages enregistrés avant l'activation du chiffrement.</summary>
public interface IMessageEncryptionJob
{
    Task<MessageEncryptionStatusDto> StatusAsync(CancellationToken ct);

    /// <summary>Faux si une exécution est déjà en cours.</summary>
    bool TryStart(string startedBy);
}
