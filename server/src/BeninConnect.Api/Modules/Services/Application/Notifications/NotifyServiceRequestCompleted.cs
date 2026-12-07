using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Shared.Application.IntegrationEvents;

namespace BeninConnect.Modules.Services.Application.Notifications;

public sealed class NotifyServiceRequestCompleted(ServicesNotifier notifier) : IDomainEventHandler<ServiceRequestCompleted>
{
    public Task Handle(ServiceRequestCompleted e, CancellationToken ct)
    {
        var r = e.Request;
        var other = r.CompletedBy == r.ClientId ? r.ProviderUserId : r.ClientId;
        var body = other == r.ClientId ? "Prestation marquée comme terminée : vous pouvez laisser un avis." : "Le client a marqué la prestation comme terminée.";
        return notifier.NotifyAsync(other, "Prestation terminée", body, r.ConversationId, ct);
    }
}
