using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Services.Application;

public sealed class NotifyProviderRejected(ServicesNotifier notifier) : IDomainEventHandler<ProviderRejected>
{
    public Task Handle(ProviderRejected e, CancellationToken ct) =>
        notifier.NotifyAsync(e.Provider.UserId, "Votre profil prestataire doit être corrigé", e.Provider.ReviewNote ?? string.Empty, null, ct);
}
