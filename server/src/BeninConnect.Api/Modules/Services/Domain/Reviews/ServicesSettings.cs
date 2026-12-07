using BeninConnect.Shared.Domain;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Services.Domain.Reviews;

/// <summary>Réglages de modération (ligne unique).</summary>
public sealed class ServicesSettings
{
    public const int SingletonId = 1;
    public int Id { get; private set; }
    public IReadOnlyList<string> AlertKeywords { get; private set; } = new List<string>();
    public int ReportThreshold { get; private set; }
    public int DailyRequestLimit { get; private set; }
    private ServicesSettings() { }

    public static ServicesSettings CreateDefault() => new()
    {
        Id = SingletonId,
        ReportThreshold = 3,
        DailyRequestLimit = 10,
        AlertKeywords = new List<string>
        {
            "western union", 
            "moneygram", 
            "paiement d'avance", 
            "paiement avant", 
            "mandat cash", 
            "escort", 
            "massage erotique", 
            "massage sensuel",
            "contenu adulte", 
            "arme", 
            "armes", 
            "munitions", 
            "viagra", 
            "medicaments sans ordonnance", 
            "ordonnance", 
            "cannabis", 
            "drogue"
        }
    };

    public void Update(IEnumerable<string> keywords, int reportThreshold, int dailyRequestLimit)
    {
        if (reportThreshold is < 1 or > 50)
        {
            throw new DomainException("Seuil de signalements : entre 1 et 50.");
        }

        if (dailyRequestLimit is < 1 or > 100)
        {
            throw new DomainException("Demandes par jour et par membre : entre 1 et 100.");
        }

        var list = keywords.Select(k => k.Trim()).Where(k => k.Length > 0).Distinct(StringComparer.OrdinalIgnoreCase).ToList();
        if (list.Count > 300 || list.Any(k => k.Length > 100))
        {
            throw new DomainException("300 mots-clés au plus, 100 caractères chacun.");
        }

        (AlertKeywords, ReportThreshold, DailyRequestLimit) = (list, reportThreshold, dailyRequestLimit);
    }
}
