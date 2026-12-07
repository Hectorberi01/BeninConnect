namespace BeninConnect.Modules.Services.Application.Abstractions;

/// <summary>Recherche texte (LIKE) sans caractères spéciaux.</summary>
public static class SearchText
{
    public static string EscapeLike(string q) => $"%{q.Replace("\\", "\\\\").Replace("%", "\\%").Replace("_", "\\_")}%";
}
