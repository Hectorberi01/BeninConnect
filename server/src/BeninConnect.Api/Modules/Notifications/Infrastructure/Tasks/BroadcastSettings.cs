namespace BeninConnect.Modules.Notifications.Infrastructure;

/// <summary>Section « Notifications:Retention » (en jours).</summary>
/// <summary>Section « Notifications:Broadcast ».</summary>
public sealed class BroadcastSettings
{
    public const string Section = "Notifications:Broadcast";

    /// <summary>Membres notifiés par passage (toutes les minutes).</summary>
    public int WaveSize { get; set; } = 1000;
}
