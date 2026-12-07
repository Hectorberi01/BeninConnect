using BeninConnect.Modules.Notifications.Application.Dtos;

namespace BeninConnect.Modules.Notifications.Application.Push;

public interface IPushSender
{
    /// <summary>Envoie les messages ; retourne les jetons qui ne sont plus valides (application désinstallée...).</summary>
    Task<IReadOnlyList<string>> SendAsync(IReadOnlyList<PushMessage> messages, CancellationToken ct);
}
