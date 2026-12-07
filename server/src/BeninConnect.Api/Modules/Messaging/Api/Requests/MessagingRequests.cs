using Microsoft.AspNetCore.SignalR;

namespace BeninConnect.Modules.Messaging.Api.Requests;

public sealed record StartConversationRequest(Guid OtherUserId);

/// <summary>PostId : partager une publication (Content facultatif).</summary>
public sealed record SendMessageRequest(string? Content, Guid? PostId = null, Guid? ReplyToId = null);

public sealed record StartSupportRequest(Guid UserId, string Content);
