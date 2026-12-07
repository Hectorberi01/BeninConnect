namespace BeninConnect.Modules.Moderation.Domain.Reports;

/// <summary>Ce qui est signalé. Mêmes noms que ReportTarget (contrat), stockés en texte.</summary>
public enum ReportTargetType
{
    Post,
    Comment,
    User,
    Community
}
