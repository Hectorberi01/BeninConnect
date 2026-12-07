using Microsoft.AspNetCore.Builder;

namespace BeninConnect.Modules.Administration.Contracts;

/// <summary>Clés des tâches de fond du module (planifiées par BackgroundJobs).</summary>
public static class AdministrationTasks
{
    public const string DailyBackup = "administration.daily-backup";
    public const string BackupMirror = "administration.backup-mirror";
    public const string BackupVerify = "administration.backup-verify";
    public const string AuditRetention = "administration.audit-retention";
}
