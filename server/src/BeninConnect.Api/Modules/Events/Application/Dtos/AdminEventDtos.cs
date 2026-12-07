namespace BeninConnect.Modules.Events.Application;

public sealed record AdminEventDto(
    Guid Id, string Title, string Category, string City, DateTimeOffset StartsAt, string OrganizerName, string? CommunityName,
    int Participants, int? Capacity);
