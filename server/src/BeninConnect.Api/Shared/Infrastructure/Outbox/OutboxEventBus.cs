using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;

namespace BeninConnect.Shared.Infrastructure.Outbox;

/// <summary>
/// Événement enregistré dans l'outbox puis distribué aussitôt dans la requête. Un abonné en échec ne bloque pas l'émetteur :
/// la tâche outbox.dispatch le relance plus tard (les abonnés déjà passés ne sont pas rejoués).
/// </summary>
public sealed class OutboxEventBus(OutboxDbContext outbox, IServiceProvider services, TimeProvider clock, ILogger<OutboxEventBus> log) : IEventBus
{
    public async Task PublishAsync<TEvent>(TEvent integrationEvent, CancellationToken ct)
        where TEvent : IIntegrationEvent
    {
        var message = OutboxMessage.Create(integrationEvent.GetType(), OutboxDispatch.Serialize(integrationEvent), clock.GetUtcNow());
        var stored = await TrySaveAsync(() => outbox.Messages.Add(message), ct);
        if (!stored)
        {
            outbox.Entry(message).State = EntityState.Detached;
            log.LogError("Outbox indisponible : {Event} distribué sans reprise possible", typeof(TEvent).Name);
        }

        var errors = await OutboxDispatch.DeliverAsync(message, integrationEvent, services, log, ct);
        if (stored)
        {
            await TrySaveAsync(() => message.Complete(errors, clock.GetUtcNow()), ct);
        }
    }

    private async Task<bool> TrySaveAsync(Action change, CancellationToken ct)
    {
        try
        {
            change();
            await outbox.SaveChangesAsync(ct);
            return true;
        }
        catch (Exception e) when (e is not OperationCanceledException)
        {
            log.LogError(e, "Écriture dans l'outbox impossible");
            return false;
        }
    }
}
