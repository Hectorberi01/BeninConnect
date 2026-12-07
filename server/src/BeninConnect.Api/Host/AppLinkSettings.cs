namespace BeninConnect.Host;

/// <summary>
/// Liens universels iOS et App Links Android : https://monbenin.com/post/… ouvre directement l'application installée.
/// Fichiers servis sous /.well-known (relayés par Caddy depuis monbenin.com). Absents (404) tant que la configuration est vide.
/// </summary>
public sealed class AppLinkSettings
{
    public const string Section = "AppLinks";

    /// <summary>Team ID Apple (10 caractères, developer.apple.com > Membership).</summary>
    public string AppleTeamId { get; set; } = string.Empty;
    public string IosBundleId { get; set; } = "com.hbatech.beninconnect.rn";
    public string AndroidPackage { get; set; } = "com.hbatech.beninconnect.rn";

    /// <summary>Empreintes SHA-256 du certificat de signature (Play Console > Intégrité de l'application), séparées par des virgules.</summary>
    public string AndroidCertSha256 { get; set; } = string.Empty;
}
