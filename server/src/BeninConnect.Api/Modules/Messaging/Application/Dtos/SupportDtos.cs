using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Identity.Contracts.Dtos;

namespace BeninConnect.Modules.Messaging.Application.Dtos;

/// <summary>UnreadCount : messages du membre pas encore lus par l'équipe.</summary>
public sealed record SupportConversationDto(Guid Id, UserDto Member, MessageDto? LastMessage, int UnreadCount, DateTimeOffset UpdatedAt);

public sealed record SupportThreadDto(Guid Id, UserDto Member, Guid OfficialId, IReadOnlyList<MessageDto> Messages);
