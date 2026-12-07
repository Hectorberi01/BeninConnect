using BeninConnect.Modules.Feed.Contracts;
using BeninConnect.Modules.Feed.Domain;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Feed.Application;

public sealed class PublishPostLiked(IEventBus bus) : IDomainEventHandler<PostLikedBy>
{
    public Task Handle(PostLikedBy e, CancellationToken ct) =>
        bus.PublishAsync(new PostLiked(e.Post.Id, e.Post.AuthorId, e.UserId, Text.Excerpt(e.Post.Content)), ct);
}
