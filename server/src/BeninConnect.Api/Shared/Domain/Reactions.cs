using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Shared.Domain;

/// <summary>Réactions autorisées sur les commentaires et les messages (une par membre).</summary>
public static class Reactions
{
    public static readonly IReadOnlyList<string> Allowed = ["❤️", "👍", "😂", "😮", "😢", "🙏"];

    public static string Normalize(string? emoji)
    {
        var value = emoji?.Trim() ?? string.Empty;
        return Allowed.Contains(value) ? value : throw new DomainException("Cette réaction n'est pas disponible.");
    }
}
