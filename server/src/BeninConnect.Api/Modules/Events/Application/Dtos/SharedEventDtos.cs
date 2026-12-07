namespace BeninConnect.Modules.Events.Application.Dtos;

/// <summary>Événement affiché sur la page de partage : jamais ceux d'une communauté privée.</summary>
public sealed record SharedEventDto(
    Guid Id, string Title, string Category, string Description, string City, string Country, DateTimeOffset StartsAt, string? ImageUrl,
    int ParticipantCount, string? CommunityName);
