using System.Net;
using System.Net.Mail;
using BeninConnect.Modules.Identity.Application;
using Microsoft.Extensions.Logging;
using BeninConnect.Modules.Identity.Application.Abstractions;

namespace BeninConnect.Modules.Identity.Infrastructure.EmailSenders;

/// <summary>Production : SMTP authentifié (Brevo, Mailjet, OVH, Gmail Workspace…), STARTTLS sur 587.</summary>
public sealed class SmtpEmailSender(EmailSettings settings, ILogger<SmtpEmailSender> logger) : IEmailSender
{
    public async Task SendAsync(string to, string subject, string textBody, CancellationToken ct)
    {
        using var message = new MailMessage(new MailAddress(settings.From, settings.FromName), new MailAddress(to))
        {
            Subject = subject,
            Body = textBody,
            IsBodyHtml = false,
            BodyEncoding = System.Text.Encoding.UTF8,
            SubjectEncoding = System.Text.Encoding.UTF8
        };
        using var client = new SmtpClient(settings.Host, settings.Port)
        {
            EnableSsl = settings.EnableSsl,
            Credentials = string.IsNullOrEmpty(settings.Username) ? null : new NetworkCredential(settings.Username, settings.Password)
        };

        try
        {
            await client.SendMailAsync(message, ct);
        }
        catch (SmtpException ex)
        {
            // Pas d'échec visible pour le membre (il peut redemander le code) ; l'erreur reste dans les journaux.
            logger.LogError(ex, "Envoi d'email impossible vers {To} ({Subject})", to, subject);
        }
    }
}
