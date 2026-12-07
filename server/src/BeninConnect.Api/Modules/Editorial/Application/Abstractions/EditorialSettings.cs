using System.Net;

namespace BeninConnect.Modules.Editorial.Application.Abstractions;

/// <summary>Section « Editorial » : compte officiel, rythme et fournisseur de rédaction.</summary>
public sealed class EditorialSettings
{
    public const string Section = "Editorial";

    /// <summary>Tâches automatiques (collecte, rédaction, publication). Faux par défaut, et toujours en revue Apple / Google.</summary>
    public bool Enabled { get; set; }

    public string OfficialName { get; set; } = "BéninConnect";
    public string OfficialEmail { get; set; } = "officiel@monbenin.com";

    public string OfficialBio { get; set; } =
        "Compte officiel de BéninConnect : actualités, culture et vie de la diaspora béninoise. Publications vérifiées par notre équipe.";

    public int CollectEveryMinutes { get; set; } = 60;
    public int DraftEveryMinutes { get; set; } = 15;
    public int PublishEveryMinutes { get; set; } = 5;
    public int MaxItemsPerSource { get; set; } = 10;

    /// <summary>Brouillons demandés au LLM par passage (coût maîtrisé).</summary>
    public int DraftBatchSize { get; set; } = 10;

    /// <summary>Publications au plus par passage (pas de rafale dans le fil).</summary>
    public int PublishBatchSize { get; set; } = 3;

    public LlmSettings Llm { get; set; } = new();
}
