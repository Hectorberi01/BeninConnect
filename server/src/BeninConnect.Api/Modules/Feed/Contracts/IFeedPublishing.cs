namespace BeninConnect.Modules.Feed.Contracts;

/// <summary>Publication au nom d'un compte (compte officiel).</summary>
public interface IFeedPublishing
{
    /// <summary>
    /// Publication publique au nom d'un compte (compte officiel, hors requête d'un membre).
    /// Communauté facultative, sans adhésion requise. Renvoie l'identifiant de la publication.
    /// </summary>
    Task<Guid> PublishAsAsync(Guid authorId, string content, Guid? communityId, IReadOnlyList<string> images, CancellationToken ct);
}
