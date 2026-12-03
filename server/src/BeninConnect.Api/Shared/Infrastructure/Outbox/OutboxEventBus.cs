using BeninConnect.Shared.Application;

namespace BeninConnect.Shared.Infrastructure.Outbox;

/// <summary>
/// Lot ouvert (requête ISender) : l'événement attend le prochain commit d'un module (même transaction) ou la fin de la requête.
/// Sinon : enregistré et distribué aussitôt. Un abonné en échec est relancé par outbox.dispatch.
/// </summary>
public sealed class OutboxEventBus(OutboxBatch batch, TimeProvider clock) : IEventBus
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
}
