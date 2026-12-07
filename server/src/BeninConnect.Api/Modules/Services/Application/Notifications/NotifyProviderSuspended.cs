using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Services.Application;

public sealed class NotifyProviderSuspended(ServicesNotifier notifier) : IDomainEventHandler<ProviderSuspended>
{
    public Task Handle(ProviderSuspended e, CancellationToken ct) =>
        notifier.NotifyAsync(e.Provider.UserId, "Votre profil prestataire est suspendu", e.Provider.ReviewNote ?? string.Empty, null, ct);
}
