namespace BeninConnect.Modules.Administration.Application.AdminBackups;

public sealed class BackupSettings
{
    public const string Section = "Backups";

    /// <summary>Dossier partagé avec le conteneur de sauvegarde (/backups en production).</summary>
    public string Directory { get; set; } = "/backups";

    public string PgDump { get; set; } = "pg_dump";

    public int TimeoutMinutes { get; set; } = 15;

    /// <summary>Sauvegarde quotidienne de la base faite par l'API (pg_dump), même connexion que l'application.</summary>
    public bool Automatic { get; set; } = true;

    /// <summary>Heure UTC de la sauvegarde quotidienne (rattrapée au démarrage si elle a été manquée).</summary>
    public TimeOnly DailyAtUtc { get; set; } = new(1, 0);

    public int KeepDays { get; set; } = 7;
    public int KeepWeeks { get; set; } = 4;
    public int KeepMonths { get; set; } = 6;

    public OffsiteSettings Offsite { get; set; } = new();
}
