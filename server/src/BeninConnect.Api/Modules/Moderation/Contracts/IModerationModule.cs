using BeninConnect.Modules.Moderation.Contracts.Dtos;

namespace BeninConnect.Modules.Moderation.Contracts;

public interface IModerationModule
{
    /// <summary>Signalements visant directement le membre, les plus récents d'abord.</summary>
    Task<IReadOnlyList<MemberReport>> GetReportsAboutMemberAsync(Guid userId, int take, CancellationToken ct);

    /// <summary>Nombre de signalements envoyés par le membre.</summary>
    Task<int> CountReportsFiledByAsync(Guid userId, CancellationToken ct);

    /// <summary>Nombre de signalements (tous statuts) par cible.</summary>
    Task<IReadOnlyDictionary<Guid, int>> CountReportsAsync(ReportTarget target, IReadOnlyCollection<Guid> targetIds, CancellationToken ct);

    /// <summary>Cibles ayant au moins un signalement ouvert.</summary>
    Task<IReadOnlyList<Guid>> GetOpenTargetIdsAsync(ReportTarget target, CancellationToken ct);

    Task<int> CountOpenAsync(CancellationToken ct);
}
