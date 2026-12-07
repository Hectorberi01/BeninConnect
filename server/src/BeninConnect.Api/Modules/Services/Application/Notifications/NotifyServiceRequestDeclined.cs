using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Modules.Services.Application.ServiceRequests;
using BeninConnect.Shared.Application.IntegrationEvents;

namespace BeninConnect.Modules.Services.Application.Notifications;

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
