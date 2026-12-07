using System.Net;

namespace BeninConnect.Modules.Identity.Infrastructure.EmailSenders;

/// <summary>Section « Email ». Provider : log (développement), resend ou smtp (production).</summary>
public sealed class EmailSettings
{
    public const string Section = "Email";

    public string Provider { get; set; } = "log";
    public string From { get; set; } = "no-reply@beninconnect.app";
    public string FromName { get; set; } = "BéninConnect";
    public string Host { get; set; } = string.Empty;
    public int Port { get; set; } = 587;
    public string Username { get; set; } = string.Empty;
    public string Password { get; set; } = string.Empty;
    public bool EnableSsl { get; set; } = true;

    /// <summary>Clé API Resend (re_...), domaine d'envoi vérifié dans Resend.</summary>
    public string ResendApiKey { get; set; } = string.Empty;

    public bool IsSmtp => Provider.Equals("smtp", StringComparison.OrdinalIgnoreCase);
    public bool IsResend => Provider.Equals("resend", StringComparison.OrdinalIgnoreCase);
}
