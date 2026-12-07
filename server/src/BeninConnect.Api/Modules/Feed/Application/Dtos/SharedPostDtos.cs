namespace BeninConnect.Modules.Feed.Application.Dtos;

/// <summary>Publication affichée sur la page de partage (hors application) : publique, non masquée, auteur existant. URL d'images absolues.</summary>
public sealed record SharedPostDto(
    Guid Id, string AuthorFirstName, string AuthorLastName, string AuthorCity, string? AuthorAvatarUrl, string Content, string? ImageUrl,
    bool HasVideo, string? Community, DateTimeOffset CreatedAt);
