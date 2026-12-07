using BeninConnect.Modules.Feed.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Feed.Domain.Posts;

namespace BeninConnect.Modules.Feed.Application.Posts;

public interface IFeedDb : IModuleDb
{
    DbSet<Post> Posts { get; }
    DbSet<Comment> Comments { get; }
    DbSet<SavedPost> SavedPosts { get; }

    /// <summary>Compteurs de commentaires et de partages : mise à jour atomique en base (jamais par SaveChanges).</summary>
    Task AdjustCountersAsync(Guid postId, int comments, int shares, CancellationToken ct);
}
