namespace BeninConnect.Modules.Moderation.Contracts.Dtos;

/// <summary>Signalement visant un membre (console). Reason et Status en texte.</summary>
public sealed record MemberReport(Guid Id, Guid ReporterId, string Reason, string Status, string Details, DateTimeOffset CreatedAt);
