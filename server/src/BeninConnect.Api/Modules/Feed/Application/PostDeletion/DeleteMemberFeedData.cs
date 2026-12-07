using BeninConnect.Modules.Feed.Domain;
using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Feed.Application.Posts;
using BeninConnect.Modules.Identity.Contracts.Events;
using BeninConnect.Shared.Application.IntegrationEvents;

namespace BeninConnect.Modules.Feed.Application.PostDeletion;

/// <summary>Compte supprimé : publications, commentaires, j'aime, réactions et enregistrements du membre effacés.</summary>
public sealed class DeleteMemberFeedData(IFeedDb db, TimeProvider clock) : IIntegrationEventHandler<MemberDeleted>
{
    public async Task Handle(MemberDeleted e, CancellationToken ct)
    {
        var id = e.UserId;
        var now = clock.GetUtcNow();

        var posts = await db.Posts.Where(p => p.AuthorId == id).ToListAsync(ct);
        var ownIds = posts.Select(p => p.Id).ToList();
        posts.ForEach(p => p.Delete()); // PostFilesReleased : fichiers effacés avec les publications
        db.Posts.RemoveRange(posts);

        // Commentaires sur les publications des autres : compteurs mis à jour après l'enregistrement
        var comments = await db.Comments.Where(c => c.AuthorId == id && !ownIds.Contains(c.PostId)).ToListAsync(ct);
        db.Comments.RemoveRange(comments);

        foreach (var post in await db.Posts.Include(p => p.Likes).Where(p => !ownIds.Contains(p.Id) && p.Likes.Any(l => l.UserId == id)).ToListAsync(ct))
        {
            post.ToggleLike(id, now); // déjà aimé : retire le j'aime
        }

        foreach (var comment in await db.Comments.Include(c => c.Reactions).Where(c => c.AuthorId != id && !ownIds.Contains(c.PostId) && c.Reactions.Any(r => r.UserId == id)).ToListAsync(ct))
        {
            comment.React(id, comment.Reactions.First(r => r.UserId == id).Emoji, now); // même emoji : retire la réaction
        }

        await db.SavedPosts.Where(s => s.UserId == id).ExecuteDeleteAsync(ct);
        await db.SaveChangesAsync(ct);
        foreach (var group in comments.GroupBy(c => c.PostId))
        {
            await db.AdjustCountersAsync(group.Key, -group.Count(), 0, ct);
        }
    }
}
