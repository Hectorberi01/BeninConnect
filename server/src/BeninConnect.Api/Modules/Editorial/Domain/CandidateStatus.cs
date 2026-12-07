namespace BeninConnect.Modules.Editorial.Domain;

public enum CandidateStatus
{
    Collected,  // récupéré depuis une source, pas encore rédigé
    Drafted,    // brouillon prêt, en attente de validation
    Approved,   // validé et programmé
    Published,
    Rejected,   // écarté par un administrateur
    Skipped,    // écarté automatiquement (hors sujet, sensible, rédaction impossible)
    Failed      // publication impossible après plusieurs essais
}
