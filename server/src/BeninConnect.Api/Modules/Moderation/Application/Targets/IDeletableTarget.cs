namespace BeninConnect.Modules.Moderation.Application;

/// <summary>Cible qui peut être supprimée.</summary>
public interface IDeletableTarget : IReportTarget
{
    Task<string> DeleteAsync(Guid targetId, CancellationToken ct);
}
