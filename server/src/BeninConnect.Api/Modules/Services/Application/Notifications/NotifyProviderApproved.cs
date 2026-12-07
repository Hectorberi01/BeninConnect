using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Services.Application;

public sealed class NotifyProviderApproved(ServicesNotifier notifier) : IDomainEventHandler<ProviderApproved>
{
    public Task Handle(ProviderApproved e, CancellationToken ct) =>
        notifier.NotifyAsync(e.Provider.UserId, "Votre profil prestataire est en ligne", "Les membres peuvent maintenant vous trouver et vous contacter.", null, ct);
}
