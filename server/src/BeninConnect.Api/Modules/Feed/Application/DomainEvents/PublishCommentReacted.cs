using BeninConnect.Modules.Feed.Contracts;
using BeninConnect.Modules.Feed.Domain;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Feed.Application;

public sealed class PublishCommentReacted(IEventBus bus) : IDomainEventHandler<CommentReactedBy>
{
    public Task Handle(CommentReactedBy e, CancellationToken ct) =>
        bus.PublishAsync(new CommentReacted(e.Comment.PostId, e.Comment.AuthorId, e.UserId, e.Emoji, Text.Excerpt(e.Comment.Content)), ct);
}
