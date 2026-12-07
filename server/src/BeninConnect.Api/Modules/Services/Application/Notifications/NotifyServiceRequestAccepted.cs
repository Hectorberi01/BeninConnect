using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Services.Application;

public sealed class NotifyServiceRequestAccepted(ServiceRequestViews views, ServicesNotifier notifier) : IDomainEventHandler<ServiceRequestAccepted>
{
    public async Task Handle(ServiceRequestAccepted e, CancellationToken ct)
    {
        var r = e.Request;
        await notifier.NotifyAsync(r.ClientId, "Demande acceptée",
            $"{await views.ProviderNameAsync(r.ProviderId, ct)} a accepté votre demande. Convenez des détails dans la conversation.", r.ConversationId, ct);
    }
}
