using BeninConnect.Modules.Feed.Domain;
using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Feed.Application;

public sealed class ReleasePostFiles(IEventBus bus) : IDomainEventHandler<PostFilesReleased>
{
    public Task Handle(PostFilesReleased e, CancellationToken ct) => bus.PublishAsync(new ImagesReleased(e.Files), ct);
}
