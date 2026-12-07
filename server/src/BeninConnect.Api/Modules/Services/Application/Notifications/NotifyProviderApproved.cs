using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Shared.Application.IntegrationEvents;

namespace BeninConnect.Modules.Services.Application.Notifications;

public sealed class NotifyProviderApproved(ServicesNotifier notifier) : IDomainEventHandler<ProviderApproved>
{
    public Task Handle(ProviderApproved e, CancellationToken ct) =>
        notifier.NotifyAsync(e.Provider.UserId, "Votre profil prestataire est en ligne", "Les membres peuvent maintenant vous trouver et vous contacter.", null, ct);
}
