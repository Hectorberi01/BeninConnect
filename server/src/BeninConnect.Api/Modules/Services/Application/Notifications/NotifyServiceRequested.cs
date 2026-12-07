using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Services.Application;

// Notifications tirées des événements de domaine de Services, publiées dans la transaction de l'agrégat.
public sealed class NotifyServiceRequested(ServiceRequestViews views, ServicesNotifier notifier) : IDomainEventHandler<ServiceRequested>
{
    public async Task Handle(ServiceRequested e, CancellationToken ct)
    {
        var r = e.Request;
        await notifier.NotifyAsync(r.ProviderUserId, $"Nouvelle demande de {await views.NameAsync(r.ClientId, ct)}", $"{e.OfferingTitle} : {r.Message}",
            r.ConversationId, ct);
    }
}
