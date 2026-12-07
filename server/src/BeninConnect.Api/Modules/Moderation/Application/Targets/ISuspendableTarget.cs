namespace BeninConnect.Modules.Moderation.Application.Targets;

/// <summary>Cible dont l'auteur peut être suspendu.</summary>
public interface ISuspendableTarget : IReportTarget
{
    /// <summary>Membre à suspendre (null : introuvable).</summary>
    Task<Guid?> MemberToSuspendAsync(Guid targetId, CancellationToken ct);
}
