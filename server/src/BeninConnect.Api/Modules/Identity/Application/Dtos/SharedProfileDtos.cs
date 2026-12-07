namespace BeninConnect.Modules.Identity.Application.Dtos;

/// <summary>Profil affiché sur la page publique (règles de confidentialité d'un visiteur anonyme). AvatarUrl absolue.</summary>
public sealed record SharedProfileDto(Guid Id, string FirstName, string LastName, string City, string Country, string AvatarColor, string? AvatarUrl);
