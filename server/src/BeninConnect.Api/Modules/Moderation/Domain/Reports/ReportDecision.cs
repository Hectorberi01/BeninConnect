namespace BeninConnect.Modules.Moderation.Domain.Reports;

/// <summary>Décision de la modération : classer, masquer la publication, supprimer le contenu, suspendre l'auteur ou le membre.</summary>
public enum ReportDecision
{
    Dismiss,
    Hide,
    Delete,
    Suspend
}
