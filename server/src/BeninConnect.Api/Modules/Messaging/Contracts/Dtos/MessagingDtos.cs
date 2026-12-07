namespace BeninConnect.Modules.Messaging.Contracts.Dtos;

/// <summary>Activité de messagerie d'un membre (console) : compteurs seulement, jamais le contenu.</summary>
public sealed record MemberMessagingStats(int Conversations, int MessagesSent, DateTimeOffset? LastMessageAt);
