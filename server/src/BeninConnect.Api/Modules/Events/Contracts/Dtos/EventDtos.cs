namespace BeninConnect.Modules.Events.Contracts.Dtos;

public sealed record EventStats(int Upcoming, int Participations);

/// <summary>Événement organisé par un membre ou auquel il est inscrit (console).</summary>
public sealed record MemberEvent(Guid Id, string Title, string City, DateTimeOffset StartsAt, bool IsOrganizer, int Participants);

public sealed record EventExportRow(
    string Title, string Category, string City, string Country, DateTimeOffset StartsAt, DateTimeOffset EndsAt, int? Capacity, int Participants);
