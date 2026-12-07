namespace BeninConnect.Modules.AppVersionManagement.Domain;

public enum UpdateStatus
{
    /// <summary>Aucune version de référence pour cette plateforme.</summary>
    Unknown,
    UpToDate,
    UpdateAvailable,
    UpdateRequired
}
