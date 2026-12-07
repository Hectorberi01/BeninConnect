namespace BeninConnect.Modules.Messaging.Infrastructure;

/// <summary>Section « Messaging » : clé de chiffrement des messages en base.</summary>
public sealed class MessageEncryptionOptions
{
    public const string Section = "Messaging";

    /// <summary>Clé AES-256 en base64 (32 octets) : Messaging__EncryptionKey, générée par « openssl rand -base64 32 ».</summary>
    public string? EncryptionKey { get; set; }

    /// <summary>Anciennes clés (base64, séparées par des virgules) : encore lues après une rotation.</summary>
    public string? PreviousEncryptionKeys { get; set; }
}
