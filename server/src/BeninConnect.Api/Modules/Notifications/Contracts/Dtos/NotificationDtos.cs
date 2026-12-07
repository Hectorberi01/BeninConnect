namespace BeninConnect.Modules.Notifications.Contracts.Dtos;

/// <summary>Téléphone d'un membre inscrit aux notifications push (console). Platform : ios, android.</summary>
public sealed record MemberDevice(string Platform, DateTimeOffset RegisteredAt, DateTimeOffset LastSeenAt);
