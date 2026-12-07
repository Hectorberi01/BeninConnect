using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Services.Application;

public sealed class NotifyServiceRequestDeclined(ServiceRequestViews views, ServicesNotifier notifier) : IDomainEventHandler<ServiceRequestDeclined>
{
    public async Task Handle(ServiceRequestDeclined e, CancellationToken ct)
    {
        var r = e.Request;
        await notifier.NotifyAsync(r.ClientId, "Demande refusée",
            $"{await views.ProviderNameAsync(r.ProviderId, ct)} n'est pas disponible pour cette demande." + (r.DeclineReason is null ? "" : $" Motif : {r.DeclineReason}"),
            r.ConversationId, ct);
    }
}
