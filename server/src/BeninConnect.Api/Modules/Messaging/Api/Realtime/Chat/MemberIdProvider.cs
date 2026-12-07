using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.SignalR;

namespace BeninConnect.Modules.Messaging.Api.Realtime.Chat;

/// <summary>Identifiant SignalR d'une connexion : l'id du membre porté par le jeton (sub).</summary>
public sealed class MemberIdProvider : IUserIdProvider
{
    public string? GetUserId(HubConnectionContext connection) =>
        connection.User.FindFirstValue(ClaimTypes.NameIdentifier) ?? connection.User.FindFirstValue("sub");
}
