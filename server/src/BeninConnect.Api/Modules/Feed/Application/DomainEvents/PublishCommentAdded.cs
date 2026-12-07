using BeninConnect.Modules.Feed.Contracts;
using BeninConnect.Modules.Feed.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Feed.Contracts.Events;
using BeninConnect.Modules.Feed.Domain.Posts;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.IntegrationEvents;

namespace BeninConnect.Modules.Feed.Application.DomainEvents;

/// <summary>Auteur de la publication, auteur du commentaire d'origine, puis mentionnés qui n'ont pas déjà été prévenus.</summary>
public sealed class PublishCommentAdded(IEventBus bus) : IDomainEventHandler<CommentAdded>
{
    public async Task Handle(CommentAdded e, CancellationToken ct)
    {
        var (post, comment, actor) = (e.Post, e.Comment, e.Comment.AuthorId);
        var excerpt = Text.Excerpt(comment.Content);
        if (post.AuthorId != actor)
        {
            await bus.PublishAsync(new PostCommented(post.Id, post.AuthorId, actor, excerpt), ct);
        }

        if (e.ParentAuthorId is { } parentAuthor && parentAuthor != actor && parentAuthor != post.AuthorId)
        {
            await bus.PublishAsync(new CommentReplied(post.Id, parentAuthor, actor, excerpt), ct);
        }

        var fresh = comment.MentionIds.Except([post.AuthorId, e.ParentAuthorId ?? Guid.Empty]).ToList();
        if (fresh.Count > 0)
        {
            await bus.PublishAsync(new MembersMentioned(post.Id, actor, fresh, excerpt, true), ct);
        }
    }
}
