namespace BeninConnect.Modules.Feed.Contracts;

/// <summary>Visibilité d'une publication pour le membre connecté.</summary>
public interface IPostVisibility
{
    /// <summary>Publication visible par le membre connecté (partage en message privé).</summary>
    Task<bool> CanSeePostAsync(Guid postId, CancellationToken ct);
}
