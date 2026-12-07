namespace BeninConnect.Modules.Identity.Application.Abstractions;

/// <summary>Envoi d'emails transactionnels (SMTP en production, journal en développement).</summary>
public interface IEmailSender
{
    Task SendAsync(string to, string subject, string textBody, CancellationToken ct);
}
