using BeninConnect.Modules.Feed.Contracts;
using BeninConnect.Modules.Feed.Domain;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Feed.Application;

// Événements de domaine de Feed traduits en événements d'intégration, dans la transaction de la publication.
public sealed class PublishPostMentions(IEventBus bus) : IDomainEventHandler<MembersMentionedInPost>
{
    public Task Handle(MembersMentionedInPost e, CancellationToken ct) =>
        bus.PublishAsync(new MembersMentioned(e.Post.Id, e.Post.AuthorId, e.Mentioned, Text.Excerpt(e.Post.Content), false), ct);
}
