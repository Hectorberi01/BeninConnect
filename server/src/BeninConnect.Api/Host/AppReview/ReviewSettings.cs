using Microsoft.EntityFrameworkCore.Metadata;

namespace BeninConnect.Host.AppReview;

/// <summary>
/// Environnement de revue Apple / Google : API et base séparées, données de démonstration remises à zéro chaque nuit.
/// En production : seule la liste Emails sert (redirection). En mode Review : compte de revue et remise à zéro.
/// </summary>
public sealed class ReviewSettings
{
    public const string Section = "Review";
    public const string EnvironmentName = "Review";

    /// <summary>Production : emails redirigés vers l'API de revue.</summary>
    public string[] Emails { get; set; } = [];

    /// <summary>Production : adresse de l'API de revue (https://review-api.monbenin.com).</summary>
    public string? ApiUrl { get; set; }

    /// <summary>Mode Review : compte donné à Apple / Google (recréé à chaque remise à zéro).</summary>
    public string? AccountEmail { get; set; }

    public string? AccountPassword { get; set; }

    /// <summary>Mode Review : heure UTC de la remise à zéro quotidienne (vide : jamais).</summary>
    public string? ResetDailyAtUtc { get; set; } = "03:00";

    /// <summary>Emails renseignés (variables vides du compose ignorées).</summary>
    public string[] ActiveEmails => Emails.Where(e => !string.IsNullOrWhiteSpace(e)).Select(e => e.Trim()).ToArray();

    public bool Redirects(string? email) =>
        !string.IsNullOrWhiteSpace(ApiUrl) && email is not null
        && ActiveEmails.Any(e => string.Equals(e, email.Trim(), StringComparison.OrdinalIgnoreCase));
}
