namespace BeninConnect.Modules.AppVersionManagement.Domain;

public enum RecipientStatus
{
    Pending,
    Sent,

    /// <summary>À jour entre la détection et l'envoi.</summary>
    Skipped,
    Failed
}
