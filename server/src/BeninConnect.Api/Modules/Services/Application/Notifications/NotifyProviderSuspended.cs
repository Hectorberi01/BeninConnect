using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Shared.Application.IntegrationEvents;

namespace BeninConnect.Modules.Services.Application.Notifications;

public sealed class NotifyProviderSuspended(ServicesNotifier notifier) : IDomainEventHandler<ProviderSuspended>
{
    public Task Handle(ProviderSuspended e, CancellationToken ct) =>
        notifier.NotifyAsync(e.Provider.UserId, "Votre profil prestataire est suspendu", e.Provider.ReviewNote ?? string.Empty, null, ct);
}
