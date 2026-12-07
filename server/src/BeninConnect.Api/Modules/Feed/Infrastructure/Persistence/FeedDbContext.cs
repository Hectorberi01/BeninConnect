using BeninConnect.Modules.Feed.Application;
using BeninConnect.Modules.Feed.Domain;
using BeninConnect.Shared.Infrastructure;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata;
using BeninConnect.Modules.Feed.Application.Posts;
using BeninConnect.Modules.Feed.Domain.Posts;

namespace BeninConnect.Modules.Feed.Infrastructure.Persistence;

/// <summary>AuthorId, UserId, CommunityId : identifiants d'autres modules, sans clé étrangère.</summary>
public sealed class FeedDbContext(DbContextOptions<FeedDbContext> options) : ModuleDbContext(options, FeedDbContext.SchemaName), IFeedDb
{
    public const string SchemaName = "feed";

    public DbSet<Post> Posts => Set<Post>();
    public DbSet<Comment> Comments => Set<Comment>();
    public DbSet<SavedPost> SavedPosts => Set<SavedPost>();

    public Task AdjustCountersAsync(Guid postId, int comments, int shares, CancellationToken ct) =>
        Posts.Where(p => p.Id == postId).ExecuteUpdateAsync(s => s
            .SetProperty(p => p.CommentCount, p => Math.Max(0, p.CommentCount + comments))
            .SetProperty(p => p.ShareCount, p => p.ShareCount + shares), ct);

    protected override void OnModelCreating(ModelBuilder b)
    {
        base.OnModelCreating(b);
        b.Entity<Post>(e =>
        {
            e.ToTable("posts");
            e.HasKey(x => x.Id);
            e.Property(x => x.Content).HasMaxLength(Post.MaxLength);
            e.Property(x => x.HiddenReason).HasMaxLength(200);
            e.HasIndex(x => x.CreatedAt);
            e.HasIndex(x => x.AuthorId);
            e.HasIndex(x => x.CommunityId);
            e.HasIndex(x => x.Tags).HasMethod("gin");
            // Écrits à la création seulement, ensuite par AdjustCountersAsync (deux commentaires simultanés ne s'écrasent pas)
            e.Property(x => x.CommentCount).Metadata.SetAfterSaveBehavior(PropertySaveBehavior.Ignore);
            e.Property(x => x.ShareCount).Metadata.SetAfterSaveBehavior(PropertySaveBehavior.Ignore);
            e.HasMany(x => x.Likes).WithOne().HasForeignKey(l => l.PostId).OnDelete(DeleteBehavior.Cascade);
            e.Navigation(x => x.Likes).UsePropertyAccessMode(PropertyAccessMode.Field);
        });

        b.Entity<PostLike>(e =>
        {
            e.ToTable("post_likes");
            e.HasKey(x => new { x.PostId, x.UserId });
        });

        b.Entity<Comment>(e =>
        {
            e.ToTable("comments");
            e.HasKey(x => x.Id);
            e.Property(x => x.Content).HasMaxLength(Comment.MaxLength);
            e.HasIndex(x => x.PostId);
            e.HasIndex(x => x.AuthorId);
            e.HasIndex(x => x.ParentId);
            e.HasOne<Post>().WithMany().HasForeignKey(x => x.PostId).OnDelete(DeleteBehavior.Cascade);
            e.HasMany(x => x.Reactions).WithOne().HasForeignKey(r => r.CommentId).OnDelete(DeleteBehavior.Cascade);
            e.Navigation(x => x.Reactions).UsePropertyAccessMode(PropertyAccessMode.Field);
        });

        b.Entity<SavedPost>(e =>
        {
            e.ToTable("saved_posts");
            e.HasKey(x => new { x.UserId, x.PostId });
            e.HasIndex(x => x.PostId);
            e.HasOne<Post>().WithMany().HasForeignKey(x => x.PostId).OnDelete(DeleteBehavior.Cascade);
        });

        b.Entity<CommentReaction>(e =>
        {
            e.ToTable("comment_reactions");
            e.HasKey(x => new { x.CommentId, x.UserId });
            e.Property(x => x.Emoji).HasMaxLength(16);
        });
    }
}
