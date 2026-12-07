using BeninConnect.Modules.Moderation.Domain;
using BeninConnect.Modules.Moderation.Application.Dtos;
using BeninConnect.Modules.Moderation.Domain.Reports;

namespace BeninConnect.Modules.Moderation.Application.Targets;

/// <summary>Ce que toute cible de signalement sait faire. Un nouveau type = une nouvelle classe, sans toucher aux handlers.</summary>
public interface IReportTarget
{
    ReportTargetType Type { get; }

    /// <summary>Auteur ou propriétaire (null : cible introuvable).</summary>
    Task<Guid?> OwnerAsync(Guid targetId, CancellationToken ct);

    /// <summary>Aperçus chargés en une requête ; une cible absente du résultat est supprimée.</summary>
    Task<IReadOnlyDictionary<Guid, TargetPreview>> PreviewsAsync(IReadOnlyCollection<Guid> targetIds, CancellationToken ct);
}
