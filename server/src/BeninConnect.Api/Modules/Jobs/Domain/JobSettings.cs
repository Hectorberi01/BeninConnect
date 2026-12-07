using BeninConnect.Shared.Domain;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Jobs.Domain;

/// <summary>Réglages communs (ligne unique) : mots-clés d'alerte et seuil de signalements.</summary>
public sealed class JobSettings
{
    public const int SingletonId = 1;

    private JobSettings()
    {
    }

    public int Id { get; private set; }
    public IReadOnlyList<string> AlertKeywords { get; private set; } = new List<string>();
    public int ReportThreshold { get; private set; }

    public static JobSettings CreateDefault() => new()
    {
        Id = SingletonId,
        ReportThreshold = 3,
        AlertKeywords = new List<string>
        {
            "frais de dossier", "frais d'inscription", "visa garanti", "western union", "moneygram", "paiement avant embauche",
            "envoyez de l'argent", "mandat cash"
        }
    };

    public void Update(IEnumerable<string> keywords, int threshold)
    {
        if (threshold is < 1 or > 50)
        {
            throw new DomainException("Seuil de signalements : entre 1 et 50.");
        }

        var list = keywords.Select(k => k.Trim()).Where(k => k.Length > 0).Distinct(StringComparer.OrdinalIgnoreCase).ToList();
        if (list.Count > 200 || list.Any(k => k.Length > 100))
        {
            throw new DomainException("200 mots-clés au plus, 100 caractères chacun.");
        }

        AlertKeywords = list;
        ReportThreshold = threshold;
    }
}
