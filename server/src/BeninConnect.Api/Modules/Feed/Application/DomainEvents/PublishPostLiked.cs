using BeninConnect.Modules.Feed.Contracts;
using BeninConnect.Modules.Feed.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Feed.Contracts.Events;
using BeninConnect.Modules.Feed.Domain.Posts;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.IntegrationEvents;

namespace BeninConnect.Modules.Feed.Application.DomainEvents;

public sealed class PublishPostLiked(IEventBus bus) : IDomainEventHandler<PostLikedBy>
{
    public Task Handle(PostLikedBy e, CancellationToken ct) =>
        bus.PublishAsync(new PostLiked(e.Post.Id, e.Post.AuthorId, e.UserId, Text.Excerpt(e.Post.Content)), ct);
}
