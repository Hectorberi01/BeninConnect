using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Modules.Services.Application.ServiceRequests;
using BeninConnect.Shared.Application.IntegrationEvents;

namespace BeninConnect.Modules.Services.Application.Notifications;

public sealed class NotifyServiceRequestCancelled(ServiceRequestViews views, ServicesNotifier notifier) : IDomainEventHandler<ServiceRequestCancelled>
{
    public async Task Handle(ServiceRequestCancelled e, CancellationToken ct)
    {
        var r = e.Request;
        await notifier.NotifyAsync(r.ProviderUserId, "Demande annulée", $"{await views.NameAsync(r.ClientId, ct)} a annulé sa demande.", r.ConversationId, ct);
    }
}
