using BeninConnect.Modules.Communities.Contracts;
using BeninConnect.Modules.Feed.Contracts;
using BeninConnect.Modules.Feed.Domain;
using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Moderation.Contracts;
using BeninConnect.Modules.Feed.Contracts.Dtos;
using BeninConnect.Modules.Feed.Domain.Posts;

namespace BeninConnect.Modules.Feed.Application.AdminFeed;

/// <summary>Publications vues par la console : noms et nombre de signalements obtenus via les contrats des autres modules.</summary>
public sealed class AdminPostReader(IMemberDirectory memberDirectory, ICommunityDirectory communityDirectory, IModerationModule moderation)
{
    public async Task<List<AdminPostDto>> DescribeAsync(IReadOnlyList<Post> posts, CancellationToken ct)
    {
        var authors = await memberDirectory.GetNamesAsync(posts.Select(p => p.AuthorId), ct);
        var groups = await communityDirectory.GetInfosAsync(posts.Where(p => p.CommunityId != null).Select(p => p.CommunityId!.Value), ct);
        var reports = await moderation.CountReportsAsync(ReportTarget.Post, posts.Select(p => p.Id).ToList(), ct);
        return posts.Select(p => new AdminPostDto(
            p.Id, p.AuthorId, authors.GetValueOrDefault(p.AuthorId) ?? "Membre supprimé",
            p.CommunityId, p.CommunityId is { } c ? groups.GetValueOrDefault(c)?.Name : null,
            p.Content, p.ImagePath, p.CreatedAt, p.Visibility.ToString(), p.Likes.Count, p.CommentCount, p.IsHidden, p.HiddenReason,
            reports.GetValueOrDefault(p.Id))).ToList();
    }
}
