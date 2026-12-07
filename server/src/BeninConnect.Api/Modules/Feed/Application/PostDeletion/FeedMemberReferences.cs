using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Feed.Application.Posts;
using BeninConnect.Shared.Application.ScheduledTasks;

namespace BeninConnect.Modules.Feed.Application.PostDeletion;

/// <summary>Membres encore présents dans ce module : mêmes colonnes que celles effacées par DeleteMemberFeedData.</summary>
public sealed class FeedMemberReferences(IFeedDb db) : IMemberReferences
{
    public async Task<IReadOnlyCollection<Guid>> MemberIdsAsync(CancellationToken ct) =>
    [
        .. await db.Posts.Select(p => p.AuthorId).Distinct().ToListAsync(ct),
        .. await db.Comments.Select(c => c.AuthorId).Distinct().ToListAsync(ct),
        .. await db.Posts.SelectMany(p => p.Likes).Select(l => l.UserId).Distinct().ToListAsync(ct),
        .. await db.Comments.SelectMany(c => c.Reactions).Select(r => r.UserId).Distinct().ToListAsync(ct),
        .. await db.SavedPosts.Select(s => s.UserId).Distinct().ToListAsync(ct)
    ];
}
