using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Identity.Domain;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Identity.Application;

/// <summary>Email vérifié → MemberVerified, écrit dans la même transaction que le compte.</summary>
public sealed class PublishMemberVerified(IEventBus bus) : IDomainEventHandler<EmailVerified>
{
    public Task Handle(EmailVerified domainEvent, CancellationToken ct) => bus.PublishAsync(new MemberVerified(domainEvent.UserId), ct);
}
