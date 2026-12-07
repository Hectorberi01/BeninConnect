using BeninConnect.Shared.Application;
using Microsoft.Extensions.DependencyInjection;
using BeninConnect.Shared.Application.IntegrationEvents;

namespace BeninConnect.Shared.Infrastructure.Outbox;

/// <summary>
/// Lot ouvert (requête ISender) : l'événement attend le prochain commit d'un module (même transaction) ou la fin de la requête.
/// Sinon : enregistré et distribué aussitôt. Un abonné en échec est relancé par outbox.dispatch.
/// </summary>
public sealed class OutboxEventBus(OutboxBatch batch, IServiceScopeFactory scopes, TimeProvider clock) : IEventBus
{
    public Task PublishAsync<TEvent>(TEvent integrationEvent, CancellationToken ct)
        where TEvent : IIntegrationEvent
    {
        var message = OutboxMessage.Create(integrationEvent.GetType(), OutboxDispatch.Serialize(integrationEvent), clock.GetUtcNow());
        if (batch.IsOpen)
        {
            batch.Add(message, integrationEvent);
            return Task.CompletedTask;
        }

        return batch.StoreAndDeliverAsync([(message, integrationEvent)], ct);
    }

    public async Task PublishNowAsync<TEvent>(TEvent integrationEvent, CancellationToken ct)
        where TEvent : IIntegrationEvent
    {
        // Scope neuf : celui de la requête en échec peut contenir des changements non enregistrés
        var message = OutboxMessage.Create(integrationEvent.GetType(), OutboxDispatch.Serialize(integrationEvent), clock.GetUtcNow());
        await using var scope = scopes.CreateAsyncScope();
        await scope.ServiceProvider.GetRequiredService<OutboxBatch>().StoreAndDeliverAsync([(message, integrationEvent)], ct);
    }
}
