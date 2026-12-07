namespace BeninConnect.Modules.Identity.Contracts;

/// <summary>Emails envoyés aux membres par les autres modules.</summary>
public interface IMemberEmails
{
    /// <summary>Email en texte brut à un membre vérifié et non suspendu ; false sinon (aucun envoi).</summary>
    Task<bool> SendEmailAsync(Guid userId, string subject, string textBody, CancellationToken ct);
}
