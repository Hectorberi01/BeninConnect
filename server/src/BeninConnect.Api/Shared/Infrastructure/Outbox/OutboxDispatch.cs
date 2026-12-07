using System.Reflection;
using System.Text.Json;
using BeninConnect.Shared.Application;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;
using BeninConnect.Shared.Application.IntegrationEvents;

namespace BeninConnect.Shared.Infrastructure.Outbox;

/// <summary>Distribution d'un message aux abonnés qui ne l'ont pas encore traité.</summary>
public static class OutboxDispatch
{
    public static readonly JsonSerializerOptions Json = new(JsonSerializerDefaults.Web);

    private static readonly MethodInfo Run = typeof(OutboxDispatch).GetMethod(nameof(RunAsync), BindingFlags.NonPublic | BindingFlags.Static)!;

    public static string Serialize(IIntegrationEvent integrationEvent) => JsonSerializer.Serialize(integrationEvent, integrationEvent.GetType(), Json);

    /// <summary>Événements par nom court : retrouve un message enregistré avant un changement de namespace.</summary>
    private static readonly Dictionary<string, Type> EventsByName = typeof(IIntegrationEvent).Assembly.GetTypes()
        .Where(t => t is { IsAbstract: false, IsInterface: false } && typeof(IIntegrationEvent).IsAssignableFrom(t))
        .GroupBy(t => t.Name)
        .Where(g => g.Count() == 1)
        .ToDictionary(g => g.Key, g => g.Single());

    /// <summary>Type enregistré, ou à défaut le même nom dans un autre namespace. null : type supprimé ou renommé.</summary>
    public static IIntegrationEvent? Deserialize(OutboxMessage message) =>
        (typeof(IIntegrationEvent).Assembly.GetType(message.Type) ?? EventsByName.GetValueOrDefault(message.Type[(message.Type.LastIndexOf('.') + 1)..])) is { } type
            ? JsonSerializer.Deserialize(message.Payload, type, Json) as IIntegrationEvent
            : null;

    /// <summary>Renvoie les erreurs des abonnés en échec ; ceux qui réussissent sont notés dans HandledBy.</summary>
    public static Task<List<string>> DeliverAsync(
        OutboxMessage message, IIntegrationEvent integrationEvent, IServiceProvider services, ILogger log, CancellationToken ct) =>
        (Task<List<string>>)Run.MakeGenericMethod(integrationEvent.GetType()).Invoke(null, [message, integrationEvent, services, log, ct])!;

    private static async Task<List<string>> RunAsync<TEvent>(
        OutboxMessage message, TEvent integrationEvent, IServiceProvider services, ILogger log, CancellationToken ct)
        where TEvent : IIntegrationEvent
    {
        var errors = new List<string>();
        foreach (var handler in services.GetServices<IIntegrationEventHandler<TEvent>>())
        {
            var name = handler.GetType().FullName!;
            if (message.HandledBy.Contains(name))
            {
                continue;
            }

            // Lot propre à l'abonné : ses propres événements partent avec ses enregistrements
            var batch = services.GetService<IEventBatch>();
            var owner = batch?.Open() == true;
            try
            {
                await handler.Handle(integrationEvent, ct);
                if (owner)
                {
                    await batch!.CompleteAsync(ct);
                }

                message.Handled(name);
            }
            catch (Exception e) when (e is not OperationCanceledException)
            {
                if (owner)
                {
                    await batch!.AbandonAsync(CancellationToken.None);
                }

                log.LogError(e, "Échec de {Handler} pour {Event}", handler.GetType().Name, typeof(TEvent).Name);
                errors.Add($"{handler.GetType().Name} : {e.Message}");
            }
        }

        return errors;
    }
}
