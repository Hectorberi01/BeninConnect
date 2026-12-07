using Microsoft.Extensions.Hosting;

namespace BeninConnect.Modules.Notifications.Infrastructure.PushInfrastructure;

/// <summary>
/// Section « Push ». Provider : expo (par défaut, jetons Expo par Expo et jetons FCM par Firebase) ou log (journal seulement).
/// FCM : compte de service Firebase (JSON) dans FcmCredentialsJson ou FcmCredentialsPath.
/// </summary>
public sealed class PushSettings
{
    public const string Section = "Push";

    public string Provider { get; set; } = "expo";

    /// <summary>Jeton d'accès Expo, obligatoire si « Enhanced Security for Push Notifications » est activé sur le projet.</summary>
    public string? ExpoAccessToken { get; set; }

    /// <summary>Contenu JSON du compte de service Firebase (variable Push__FcmCredentialsJson).</summary>
    public string? FcmCredentialsJson { get; set; }

    /// <summary>Chemin du fichier JSON du compte de service, si FcmCredentialsJson est vide.</summary>
    public string? FcmCredentialsPath { get; set; }

    public bool IsExpo => Provider.Equals("expo", StringComparison.OrdinalIgnoreCase);

    public bool HasFcmCredentials => !string.IsNullOrWhiteSpace(FcmCredentialsJson) || !string.IsNullOrWhiteSpace(FcmCredentialsPath);
}
