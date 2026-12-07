using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Shared.Application.IntegrationEvents;

namespace BeninConnect.Modules.Services.Application.Notifications;

public sealed class NotifyProviderRejected(ServicesNotifier notifier) : IDomainEventHandler<ProviderRejected>
{
    public Task Handle(ProviderRejected e, CancellationToken ct) =>
        notifier.NotifyAsync(e.Provider.UserId, "Votre profil prestataire doit être corrigé", e.Provider.ReviewNote ?? string.Empty, null, ct);
}
