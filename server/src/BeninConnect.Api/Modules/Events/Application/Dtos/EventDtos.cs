namespace BeninConnect.Modules.Events.Application.Dtos;

public sealed record EventDto(
    Guid Id, string Title, string Description, string Category, string City, string Country, string Address,
    DateTimeOffset StartsAt, DateTimeOffset EndsAt, Guid OrganizerId, Guid? CommunityId, string? ImagePath,
    int? Capacity, IReadOnlyList<Guid> ParticipantIds);

public sealed record ParticipationDto(bool IsParticipating, EventDto Event);
