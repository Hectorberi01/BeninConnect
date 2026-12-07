namespace BeninConnect.Modules.Administration.Application.AdminBackups;

/// <summary>État partagé de la sauvegarde automatique (affiché dans la console).</summary>
public sealed class BackupScheduleState
{
    public DateTimeOffset? LastRunAt { get; set; }
    public string? LastError { get; set; }
}
