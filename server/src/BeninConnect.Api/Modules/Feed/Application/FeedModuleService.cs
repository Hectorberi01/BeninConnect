using BeninConnect.Modules.Communities.Contracts;
using BeninConnect.Modules.Feed.Contracts;
using BeninConnect.Modules.Feed.Domain;
using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Feed.Application.AdminFeed;
using BeninConnect.Modules.Feed.Application.Posts;
using BeninConnect.Modules.Feed.Contracts.Dtos;
using BeninConnect.Modules.Feed.Contracts.Events;
using BeninConnect.Modules.Feed.Domain.Posts;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.IntegrationEvents;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Feed.Application;

/// <summary>Implémentation des contrats publics du module (modération, statistiques, visibilité, publication).</summary>
public sealed class FeedModuleService(IFeedDb db, AdminPostReader reader, PostAccess access, ICommunityDirectory communityDirectory, IEventBus bus, TimeProvider clock)
    : IFeedModeration, IFeedStatistics, IPostVisibility, IFeedPublishing, IModuleStatistics
{
    public async Task<Guid> PublishAsAsync(Guid authorId, string content, Guid? communityId, IReadOnlyList<string> images, CancellationToken ct)
    {
        var errors = PostRules.Images(images).ToList();
        if (errors.Count > 0)
        {
            throw new DomainException(errors[0].Item2);
        }

        if (communityId is { } id && !(await communityDirectory.GetInfosAsync([id], ct)).ContainsKey(id))
        {
            throw new NotFoundException("Communauté");
        }

        var post = Post.Create(Guid.NewGuid(), authorId, communityId, content, null, PostVisibility.Public, clock.GetUtcNow(), images: images);
        db.Posts.Add(post);
        await bus.PublishAsync(new OfficialPostPublished(post.Id, authorId, Text.Excerpt(content, 120)), ct);
        await db.SaveChangesAsync(ct);
        return post.Id;
    }

    public async Task<IReadOnlyDictionary<Guid, ContentPreview>> GetPostPreviewsAsync(IEnumerable<Guid> ids, CancellationToken ct)
    {
        var list = ids.Distinct().ToList();
        return await db.Posts.AsNoTracking().Where(p => list.Contains(p.Id))
            .Select(p => new ContentPreview(p.Id, p.Content, p.AuthorId, p.Id)).ToDictionaryAsync(p => p.Id, ct);
    }

    public async Task<IReadOnlyDictionary<Guid, ContentPreview>> GetCommentPreviewsAsync(IEnumerable<Guid> ids, CancellationToken ct)
    {
        var list = ids.Distinct().ToList();
        return await db.Comments.AsNoTracking().Where(c => list.Contains(c.Id))
            .Select(c => new ContentPreview(c.Id, c.Content, c.AuthorId, c.PostId)).ToDictionaryAsync(c => c.Id, ct);
    }

    public async Task HidePostAsync(Guid postId, string reason, CancellationToken ct)
    {
        var post = await db.Posts.FirstOrDefaultAsync(p => p.Id == postId, ct) ?? throw new NotFoundException("Publication");
        post.Hide(reason);
        await db.SaveChangesAsync(ct);
    }

    /// <summary>Suppression par la modération : photos et vidéo libérées, comme pour une suppression par l'auteur.</summary>
    public async Task DeletePostAsync(Guid postId, CancellationToken ct)
    {
        var post = await db.Posts.FirstOrDefaultAsync(p => p.Id == postId, ct) ?? throw new NotFoundException("Publication");
        post.Delete(); // PostFilesReleased
        db.Posts.Remove(post);
        await db.SaveChangesAsync(ct);
    }

    public async Task<bool> CanSeePostAsync(Guid postId, CancellationToken ct) =>
        await (await access.VisibleAsync(db.Posts.AsNoTracking(), ct)).AnyAsync(p => p.Id == postId, ct);

    public async Task DeleteCommentAsync(Guid commentId, CancellationToken ct)
    {
        var comment = await db.Comments.FirstOrDefaultAsync(c => c.Id == commentId, ct) ?? throw new NotFoundException("Commentaire");
        var replies = await db.Comments.Where(c => c.ParentId == commentId).ToListAsync(ct);
        var post = await db.Posts.FirstOrDefaultAsync(p => p.Id == comment.PostId, ct);
        if (post?.PinnedCommentId == commentId)
        {
            post.PinComment(null);
        }

        db.Comments.RemoveRange(replies);
        db.Comments.Remove(comment);
        await db.SaveChangesAsync(ct);
        await db.AdjustCountersAsync(comment.PostId, -(replies.Count + 1), 0, ct);
    }

    public async Task<IReadOnlyDictionary<Guid, int>> CountPostsByAuthorAsync(IReadOnlyCollection<Guid>? authorIds, CancellationToken ct)
    {
        var posts = db.Posts.AsNoTracking();
        if (authorIds is not null)
        {
            posts = posts.Where(p => authorIds.Contains(p.AuthorId));
        }

        return await posts.GroupBy(p => p.AuthorId).Select(g => new { g.Key, Count = g.Count() }).ToDictionaryAsync(x => x.Key, x => x.Count, ct);
    }

    public async Task<IReadOnlyDictionary<Guid, int>> CountCommentsByAuthorAsync(IReadOnlyCollection<Guid>? authorIds, CancellationToken ct)
    {
        var comments = db.Comments.AsNoTracking();
        if (authorIds is not null)
        {
            comments = comments.Where(c => authorIds.Contains(c.AuthorId));
        }

        return await comments.GroupBy(c => c.AuthorId).Select(g => new { g.Key, Count = g.Count() }).ToDictionaryAsync(x => x.Key, x => x.Count, ct);
    }

    public async Task<IReadOnlyDictionary<Guid, int>> CountPostsByCommunityAsync(CancellationToken ct) =>
        await db.Posts.AsNoTracking().Where(p => p.CommunityId != null).GroupBy(p => p.CommunityId!.Value)
            .Select(g => new { g.Key, Count = g.Count() }).ToDictionaryAsync(x => x.Key, x => x.Count, ct);

    public async Task<IReadOnlyList<AdminPostDto>> GetRecentPostsForAdminAsync(Guid authorId, int take, CancellationToken ct)
    {
        var posts = await db.Posts.AsNoTracking().Include(p => p.Likes).Where(p => p.AuthorId == authorId)
            .OrderByDescending(p => p.CreatedAt).Take(take).ToListAsync(ct);
        return await reader.DescribeAsync(posts, ct);
    }

    public async Task<FeedStats> GetStatsAsync(DateTimeOffset since, CancellationToken ct) => new(
        await db.Posts.CountAsync(ct),
        await db.Posts.CountAsync(p => p.IsHidden, ct),
        await db.Comments.CountAsync(ct),
        await db.Posts.AsNoTracking().Where(p => p.CreatedAt >= since).Select(p => p.CreatedAt).ToListAsync(ct));

    public async Task<IReadOnlyList<DateTimeOffset>> GetCommentDatesAsync(DateTimeOffset since, CancellationToken ct) =>
        await db.Comments.AsNoTracking().Where(c => c.CreatedAt >= since).Select(c => c.CreatedAt).ToListAsync(ct);

    public async Task<IReadOnlyList<LabelCount>> CountTablesAsync(CancellationToken ct) =>
    [
        new("Publications", await db.Posts.CountAsync(ct)),
        new("Commentaires", await db.Comments.CountAsync(ct))
    ];
}
