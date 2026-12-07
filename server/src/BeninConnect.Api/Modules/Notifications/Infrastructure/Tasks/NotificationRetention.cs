namespace BeninConnect.Modules.Notifications.Infrastructure.Tasks;

public sealed class NotificationRetention
{
    public const string Section = "Notifications:Retention";

    public int ReadDays { get; set; } = 90;
    public int AllDays { get; set; } = 180;

    /// <summary>Appareil push sans activité depuis ce délai (application désinstallée, jeton périmé).</summary>
    public int DeviceDays { get; set; } = 180;
}
