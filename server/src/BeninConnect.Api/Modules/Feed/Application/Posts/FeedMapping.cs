using BeninConnect.Modules.Feed.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using BeninConnect.Modules.Feed.Application.Dtos;
using BeninConnect.Modules.Feed.Domain.Posts;
using BeninConnect.Shared.Application.Common;

namespace BeninConnect.Modules.Feed.Application.Posts;

public static class FeedMapping
{
    /// <summary>Nécessite l'inclusion de Likes.</summary>
    public static PostDto ToDto(this Post p) => new(
        p.Id, p.AuthorId, p.CommunityId, p.Content, p.ImagePath, p.CreatedAt, p.Visibility,
        p.Likes.Select(l => l.UserId).ToList(), p.CommentCount, p.ShareCount, p.EditedAt, p.VideoPath,
        p.Images.Count > 0 ? p.Images : p.ImagePath is { } image && p.VideoPath is null ? [image] : [],
        p.MentionIds, p.PinnedAt, p.PinnedCommentId);

    /// <summary>Fichiers envoyés par le membre (photos ou miniature, vidéo), à effacer avec la publication.</summary>
    public static List<string> Files(this Post p) => p.MediaFiles().ToList();

    /// <summary>Nécessite l'inclusion de Reactions.</summary>
    public static CommentDto ToDto(this Comment c) =>
        new(c.Id, c.PostId, c.AuthorId, c.Content, c.CreatedAt, c.Reactions.ToDto(), c.ParentId, c.MentionIds);
}
