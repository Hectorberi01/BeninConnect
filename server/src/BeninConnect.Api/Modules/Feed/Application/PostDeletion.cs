using BeninConnect.Modules.Feed.Contracts;
using BeninConnect.Modules.Feed.Domain;
using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Feed.Application;

/// <summary>Suppression d'une publication par son auteur (commentaires et j'aime inclus).</summary>
public sealed record DeleteMyPostCommand(Guid Id) : ICommand<bool>;

public sealed class DeleteMyPostHandler(IFeedDb db, IEventBus bus, ICurrentUser me) : IRequestHandler<DeleteMyPostCommand, bool>
{
    public async Task<bool> Handle(DeleteMyPostCommand request, CancellationToken ct)
    {
        var post = await db.Posts.FirstOrDefaultAsync(p => p.Id == request.Id, ct) ?? throw new NotFoundException("Publication");
        if (post.AuthorId != me.Id)
        {
            throw new ForbiddenException("Vous ne pouvez supprimer que vos propres publications.");
        }

        db.Posts.Remove(post);
        if (post.Files() is { Count: > 0 } files)
        {
            await bus.PublishAsync(new ImagesReleased(files), ct);
        }

        await db.SaveChangesAsync(ct);

        return true;
    }
}

/// <summary>Modification par l'auteur ; l'ancienne photo remplacée est effacée du stockage.</summary>
public sealed record UpdatePostCommand(
    Guid Id, string Content, string? ImagePath, PostVisibility Visibility, string? VideoPath = null,
    IReadOnlyList<string>? Images = null, IReadOnlyList<Guid>? Mentions = null)
    : ICommand<PostDto>, IValidatable
{
    public IEnumerable<(string, string)> Validate() =>
        Rules.Length(nameof(Content), Content, "La publication", 3, Post.MaxLength)
            .Concat(Rules.ImagePath(nameof(ImagePath), ImagePath))
            .Concat(Rules.VideoPath(nameof(VideoPath), VideoPath))
            .Concat(PostRules.Images(Images));
}

public sealed class UpdatePostHandler(IFeedDb db, IEventBus bus, IMemberDirectory memberDirectory, IMemberRelations memberRelations, ICurrentUser me, TimeProvider clock) : IRequestHandler<UpdatePostCommand, PostDto>
{
    public async Task<PostDto> Handle(UpdatePostCommand request, CancellationToken ct)
    {
        var post = await db.Posts.Include(p => p.Likes).FirstOrDefaultAsync(p => p.Id == request.Id, ct) ?? throw new NotFoundException("Publication");
        if (post.AuthorId != me.Id)
        {
            throw new ForbiddenException("Vous ne pouvez modifier que vos propres publications.");
        }

        var previous = post.Files();
        var previousMentions = post.MentionIds.ToList();
        var mentions = SocialText.Mentions(request.Mentions, me.Id);
        if (mentions.Count > 0)
        {
            var names = await memberDirectory.GetNamesAsync(mentions, ct);
            var blocked = await memberRelations.GetBlockedRelationsAsync(me.Id, ct);
            mentions = mentions.Where(id => names.ContainsKey(id) && !blocked.Contains(id)).ToList();
        }

        post.Edit(request.Content, string.IsNullOrWhiteSpace(request.ImagePath) ? null : request.ImagePath, request.Visibility, clock.GetUtcNow(),
            string.IsNullOrWhiteSpace(request.VideoPath) ? null : request.VideoPath, request.Images, mentions);
        if (previous.Except(post.Files()).ToList() is { Count: > 0 } replaced)
        {
            await bus.PublishAsync(new ImagesReleased(replaced), ct);
        }

        if (post.MentionIds.Except(previousMentions).ToList() is { Count: > 0 } added)
        {
            await bus.PublishAsync(new MembersMentioned(post.Id, me.Id, added, Text.Excerpt(post.Content), false), ct);
        }

        await db.SaveChangesAsync(ct);

        return post.ToDto();
    }
}

/// <summary>Compte supprimé : publications, commentaires, j'aime, réactions et enregistrements du membre effacés.</summary>
public sealed class DeleteMemberFeedData(IFeedDb db, IEventBus bus, TimeProvider clock) : IIntegrationEventHandler<MemberDeleted>
{
    public async Task Handle(MemberDeleted e, CancellationToken ct)
    {
        var id = e.UserId;
        var now = clock.GetUtcNow();

        var posts = await db.Posts.Where(p => p.AuthorId == id).ToListAsync(ct);
        var images = posts.SelectMany(p => p.Files()).ToList();
        var ownIds = posts.Select(p => p.Id).ToList();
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
        if (images.Count > 0)
        {
            await bus.PublishAsync(new ImagesReleased(images), ct);
        }
    }
}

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
