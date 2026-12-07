using BeninConnect.Modules.Messaging.Application;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.SignalR;
using BeninConnect.Modules.Messaging.Application.Conversations;
using BeninConnect.Modules.Messaging.Application.Dtos;

namespace BeninConnect.Modules.Messaging.Api.Realtime.Chat;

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
