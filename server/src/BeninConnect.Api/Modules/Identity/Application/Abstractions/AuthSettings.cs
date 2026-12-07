namespace BeninConnect.Modules.Identity.Application.Abstractions;

public sealed class AuthSettings
{
    /// <summary>Code fixe (développement uniquement : refusé en production). null = code aléatoire.</summary>
    public string? FixedVerificationCode { get; set; }

    public int PasswordResetMinutes { get; set; } = 30;
}
