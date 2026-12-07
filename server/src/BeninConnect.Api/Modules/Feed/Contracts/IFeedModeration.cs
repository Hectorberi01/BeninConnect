using BeninConnect.Modules.Feed.Contracts.Dtos;

namespace BeninConnect.Modules.Feed.Contracts;

/// <summary>Modération et fiche admin : aperçus, masquage, suppression, publications récentes d'un membre.</summary>
public interface IFeedModeration
{
    Task<IReadOnlyDictionary<Guid, ContentPreview>> GetPostPreviewsAsync(IEnumerable<Guid> ids, CancellationToken ct);

    Task<IReadOnlyDictionary<Guid, ContentPreview>> GetCommentPreviewsAsync(IEnumerable<Guid> ids, CancellationToken ct);

    Task HidePostAsync(Guid postId, string reason, CancellationToken ct);

    Task DeletePostAsync(Guid postId, CancellationToken ct);

    Task DeleteCommentAsync(Guid commentId, CancellationToken ct);

    Task<IReadOnlyList<AdminPostDto>> GetRecentPostsForAdminAsync(Guid authorId, int take, CancellationToken ct);
}
