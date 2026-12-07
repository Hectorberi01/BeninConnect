using BeninConnect.Modules.Moderation.Domain;
using BeninConnect.Shared.Domain;
using BeninConnect.Modules.Moderation.Domain.Reports;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Moderation.Application.Targets;

/// <summary>Stratégies de cible, choisies par type ; une capacité absente donne le refus correspondant.</summary>
public sealed class ReportTargets(IEnumerable<IReportTarget> targets)
{
    private readonly Dictionary<ReportTargetType, IReportTarget> byType = targets.ToDictionary(t => t.Type);

    public IReportTarget For(ReportTargetType type) =>
        byType.TryGetValue(type, out var target) ? target : throw new InvalidOperationException($"Aucune stratégie pour la cible {type}.");

    public IHideableTarget Hideable(ReportTargetType type) =>
        For(type) as IHideableTarget ?? throw new DomainException("Seule une publication peut être masquée.");

    public IDeletableTarget Deletable(ReportTargetType type) =>
        For(type) as IDeletableTarget ?? throw new DomainException("Un membre se suspend, il ne se supprime pas.");

    public ISuspendableTarget Suspendable(ReportTargetType type) =>
        For(type) as ISuspendableTarget ?? throw new DomainException("Une communauté ne peut pas être suspendue.");
}
