namespace BeninConnect.Modules.AppVersionManagement.Application.Abstractions;

/// <summary>Section « AppVersions ».</summary>
public sealed class AppVersionSettings
{
    public const string Section = "AppVersions";

    public string AppCode { get; set; } = "beninconnect";
    public string AppName { get; set; } = "BéninConnect";

    /// <summary>Installations vues depuis ce délai : comptées dans les statistiques et les relances.</summary>
    public int ActiveDays { get; set; } = 90;

    /// <summary>Un membre relancé ne l'est pas de nouveau avant ce délai.</summary>
    public int NotifyEveryDays { get; set; } = 7;

    /// <summary>Installations sans nouvelle depuis ce délai supprimées.</summary>
    public int ForgetAfterDays { get; set; } = 365;

    public int SendBatchSize { get; set; } = 200;

    public Dictionary<string, string> StoreUrls { get; set; } = new()
    {
        ["ios"] = "https://apps.apple.com/app/id6832112483",
        ["android"] = "https://play.google.com/store/apps/details?id=com.hbatech.beninconnect.rn",
    };

    /// <summary>Ancien réglage MobileApp:MinimumVersion : minimum commun, ajouté à celui saisi dans la console (le plus élevé l'emporte).</summary>
    public string? LegacyMinimumVersion { get; set; }
}
