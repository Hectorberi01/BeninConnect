namespace BeninConnect.Modules.Notifications.Application;

public interface IPushSender
{
    /// <summary>Envoie les messages ; retourne les jetons qui ne sont plus valides (application désinstallée...).</summary>
    Task<IReadOnlyList<string>> SendAsync(IReadOnlyList<PushMessage> messages, CancellationToken ct);
}
