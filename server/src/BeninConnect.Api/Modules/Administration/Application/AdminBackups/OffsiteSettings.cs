namespace BeninConnect.Modules.Administration.Application.AdminBackups;

/// <summary>Copie des sauvegardes dans un bucket S3 compatible (Cloudflare R2…). Désactivée sans Bucket.</summary>
public sealed class OffsiteSettings
{
    public string Bucket { get; set; } = string.Empty;
    public string ServiceUrl { get; set; } = string.Empty;
    public string Region { get; set; } = "auto";
    public string AccessKey { get; set; } = string.Empty;
    public string SecretKey { get; set; } = string.Empty;
    public string Prefix { get; set; } = "backups/";

    /// <summary>Copies distantes absentes du serveur supprimées au-delà de ce délai.</summary>
    public int RetentionDays { get; set; } = 90;

    public int IntervalMinutes { get; set; } = 60;

    /// <summary>Copier aussi les archives de photos (backups/media).</summary>
    public bool IncludeMedia { get; set; } = true;

    public bool Enabled => !string.IsNullOrWhiteSpace(Bucket);
}
