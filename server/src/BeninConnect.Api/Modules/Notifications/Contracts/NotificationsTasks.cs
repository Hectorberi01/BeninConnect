namespace BeninConnect.Modules.Notifications.Contracts;

/// <summary>Clés des tâches de fond du module (planifiées par BackgroundJobs).</summary>
public static class NotificationsTasks
{
    public const string Purge = "notifications.purge";
    public const string Broadcasts = "notifications.broadcasts";
}
