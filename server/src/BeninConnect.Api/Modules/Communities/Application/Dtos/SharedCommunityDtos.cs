namespace BeninConnect.Modules.Communities.Application.Dtos;

/// <summary>Présentation d'une communauté sur la page de partage : jamais son contenu.</summary>
public sealed record SharedCommunityDto(
    Guid Id, string Name, string Category, string Description, string City, string Country, bool IsPrivate, string? CoverImageUrl, int MemberCount);
