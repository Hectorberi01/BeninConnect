namespace BeninConnect.Modules.Jobs.Application.Abstractions;

/// <summary>Chiffrement des secrets saisis dans la console.</summary>
public interface ISecretProtector
{
    string Protect(string secret);

    /// <summary>Null si illisible (clé de chiffrement changée).</summary>
    string? Unprotect(string protectedSecret);
}
