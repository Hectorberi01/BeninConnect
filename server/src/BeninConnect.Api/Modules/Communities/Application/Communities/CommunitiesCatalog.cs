using BeninConnect.Modules.Communities.Domain;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Communities.Application;

public static class CommunitiesCatalog
{
    public static readonly string[] Categories =
        ["Villes & régions", "Études", "Entrepreneuriat", "Culture", "Emploi", "Entraide", "Tech", "Gastronomie", "Famille"];

    /// <summary>Nécessite l'inclusion de Members.</summary>
    public static CommunityDto ToDto(this Community c) => new(
        c.Id, c.Name, c.Description, c.Category, c.Country, c.City, c.Visibility, c.CoverImage, c.OwnerId,
        c.Members.Where(m => m.Role == CommunityRole.Moderator).Select(m => m.UserId).ToList(),
        c.CreatedAt, c.Members.Select(m => m.UserId).ToList());
}
