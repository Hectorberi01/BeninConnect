using BeninConnect.Modules.Messaging.Application.Dtos;

namespace BeninConnect.Modules.Messaging.Application.Conversations;

/// <summary>Signature des liens de pièces jointes (le jeton de session n'est jamais mis dans une URL).</summary>
public interface IAttachmentLinks
{
    AttachmentLinkDto Create(Guid messageId, Guid userId);

    /// <summary>Membre du lien, ou null si la signature est fausse ou expirée.</summary>
    Guid? Verify(Guid messageId, Guid? userId, long? expires, string? signature);
}
