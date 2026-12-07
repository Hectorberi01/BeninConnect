namespace BeninConnect.Modules.Moderation.Contracts;

/// <summary>Type de contenu signalé (contrat public : utilisé par Feed, Identity et l'API JSON).</summary>
public enum ReportTarget
{
    Post,
    Comment,
    User,
    Community
}
