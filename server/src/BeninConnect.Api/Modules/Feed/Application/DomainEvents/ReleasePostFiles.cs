using BeninConnect.Modules.Feed.Domain;
using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Feed.Application.Posts;
using BeninConnect.Modules.Media.Contracts.Events;
using BeninConnect.Shared.Application.IntegrationEvents;

namespace BeninConnect.Modules.Feed.Application.DomainEvents;

public sealed class ReleasePostFiles(IEventBus bus) : IDomainEventHandler<PostFilesReleased>
{
    public Task Handle(PostFilesReleased e, CancellationToken ct) => bus.PublishAsync(new ImagesReleased(e.Files), ct);
}
