namespace BeninConnect.Shared.Application;

/// <summary>Liens publics, magasins d'applications et liens universels (ouverture directe dans l'app).</summary>
public sealed class ShareSettings
{
    public const string Section = "Share";

    public string SiteUrl { get; set; } = "https://monbenin.com";
    public string ApiUrl { get; set; } = "https://api.monbenin.com";
    public string AppStoreUrl { get; set; } = "https://apps.apple.com/fr/app/b%C3%A9ninconnect/id6832112483";
    public string PlayStoreUrl { get; set; } = "https://play.google.com/store/apps/details?id=com.hbatech.beninconnect.rn";
    public string AppleAppId { get; set; } = "6832112483";
    public string AppScheme { get; set; } = "beninconnect";
}
