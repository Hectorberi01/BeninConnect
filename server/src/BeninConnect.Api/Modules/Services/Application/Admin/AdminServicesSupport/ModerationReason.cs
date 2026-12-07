using BeninConnect.Shared.Domain;

namespace BeninConnect.Modules.Services.Application;

/// <summary>Motif obligatoire d'une décision de modération.</summary>
public static class ModerationReason
{
    public static string Require(string? reason)
    {
        var text = (reason ?? string.Empty).Trim();
        return text.Length >= 3 ? text : throw new DomainException("Indiquez le motif.");
    }
}
