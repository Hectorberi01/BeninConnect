using System.Security.Cryptography;
using BeninConnect.Modules.Identity.Domain;
using BeninConnect.Modules.Identity.Application.Abstractions;

namespace BeninConnect.Modules.Identity.Application.Auth;

internal static class AuthEmails
{
    public static string NewCode(AuthSettings settings) => settings.FixedVerificationCode ?? RandomNumberGenerator.GetInt32(0, 1_000_000).ToString("D6");

    public static Task SendVerificationAsync(IEmailSender email, User user, string code, CancellationToken ct) =>
        email.SendAsync(user.Email, $"{code} est votre code BéninConnect",
            $"Bonjour {user.FirstName},\n\nVotre code de vérification BéninConnect : {code}\n\n" +
            "Saisissez-le dans l'application pour activer votre compte.\nSi vous n'êtes pas à l'origine de cette inscription, ignorez cet email.\n\nL'équipe BéninConnect", ct);

    public static Task SendResetAsync(IEmailSender email, User user, string code, int minutes, CancellationToken ct) =>
        email.SendAsync(user.Email, "Réinitialisation de votre mot de passe BéninConnect",
            $"Bonjour {user.FirstName},\n\nVotre code de réinitialisation : {code} (valable {minutes} minutes).\n\n" +
            "Si vous n'avez rien demandé, ignorez cet email : votre mot de passe reste inchangé.\n\nL'équipe BéninConnect", ct);
}
