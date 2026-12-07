using BeninConnect.Modules.Messaging.Application;
using BeninConnect.Modules.Messaging.Infrastructure.Realtime;
using BeninConnect.Shared.Application;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.SignalR;
using BeninConnect.Modules.Messaging.Application.Queries;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Messaging.Api.Realtime.Chat;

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
