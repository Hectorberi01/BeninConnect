using System.Security.Claims;
using BeninConnect.Modules.Messaging.Application;
using BeninConnect.Modules.Messaging.Infrastructure.Realtime;
using BeninConnect.Shared.Application;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.SignalR;

namespace BeninConnect.Modules.Messaging.Api.Realtime;

/// <summary>
/// Canal temps réel de la messagerie (/hubs/chat).
/// Serveur → client : messageCreated(message), messageUpdated(message), conversationRead(conversationId, readerId),
/// typing(conversationId, userId). Client → serveur : Typing(conversationId), au plus toutes les 3 secondes.
/// </summary>
[Authorize]
public sealed class ChatHub(ISender sender, PresenceTracker presence) : Hub
{
    public override Task OnConnectedAsync()
    {
        if (UserGuid is { } id)
        {
            presence.Connected(id);
        }

        return base.OnConnectedAsync();
    }

    public override Task OnDisconnectedAsync(Exception? exception)
    {
        if (UserGuid is { } id)
        {
            presence.Disconnected(id);
        }

        return base.OnDisconnectedAsync(exception);
    }

    /// <summary>« En train d'écrire » : relayé aux autres participants de la discussion.</summary>
    public async Task Typing(Guid conversationId)
    {
        if (UserGuid is not { } me)
        {
            return;
        }

        var others = await sender.Send(new GetTypingRecipientsQuery(conversationId, me));
        if (others.Count > 0)
        {
            await Clients.Users(others.Select(id => id.ToString()).ToList()).SendAsync("typing", conversationId, me);
        }
    }

    private Guid? UserGuid => Guid.TryParse(Context.UserIdentifier, out var id) ? id : null;
}

/// <summary>Identifiant SignalR d'une connexion : l'id du membre porté par le jeton (sub).</summary>
public sealed class MemberIdProvider : IUserIdProvider
{
    public string? GetUserId(HubConnectionContext connection) =>
        connection.User.FindFirstValue(ClaimTypes.NameIdentifier) ?? connection.User.FindFirstValue("sub");
}

public sealed class SignalRChatNotifier(IHubContext<ChatHub> hub) : IChatNotifier
{
    public Task MessageCreatedAsync(IReadOnlyCollection<Guid> userIds, MessageDto message, CancellationToken ct) =>
        To(userIds).SendAsync("messageCreated", message, ct);

    public Task MessageUpdatedAsync(IReadOnlyCollection<Guid> userIds, MessageDto message, CancellationToken ct) =>
        To(userIds).SendAsync("messageUpdated", message, ct);

    public Task ConversationReadAsync(IReadOnlyCollection<Guid> userIds, Guid conversationId, Guid readerId, CancellationToken ct) =>
        To(userIds).SendAsync("conversationRead", conversationId, readerId, ct);

    private IClientProxy To(IReadOnlyCollection<Guid> userIds) => hub.Clients.Users(userIds.Select(id => id.ToString()).ToList());
}
