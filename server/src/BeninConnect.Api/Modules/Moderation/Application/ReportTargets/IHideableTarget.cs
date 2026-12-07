namespace BeninConnect.Modules.Moderation.Application;

/// <summary>Cible qui peut être masquée.</summary>
public interface IHideableTarget : IReportTarget
{
    Task<string> HideAsync(Guid targetId, string reason, CancellationToken ct);
}
