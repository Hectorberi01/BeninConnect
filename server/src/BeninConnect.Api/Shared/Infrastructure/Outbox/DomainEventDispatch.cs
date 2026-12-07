using System.Reflection;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using BeninConnect.Shared.Application.IntegrationEvents;
using BeninConnect.Shared.Domain.DomainEvents;

namespace BeninConnect.Shared.Infrastructure.Outbox;

/// <summary>Événements de domaine des entités suivies, remis à leurs handlers avant l'enregistrement.</summary>
internal static class DomainEventDispatch
{
    private const int MaxPasses = 10;

    private static readonly MethodInfo Run = typeof(DomainEventDispatch).GetMethod(nameof(RunAsync), BindingFlags.NonPublic | BindingFlags.Static)!;

    public static bool HasEvents(DbContext context) => Raisers(context).Any(r => r.HasDomainEvents());

    /// <summary>Un handler peut en lever d'autres : on recommence tant qu'il en reste (10 passes au plus).</summary>
    public static async Task DispatchAsync(DbContext context, IServiceProvider services, CancellationToken ct)
    {
        for (var pass = 0; pass < MaxPasses; pass++)
        {
            var events = Raisers(context).SelectMany(r => r.PullDomainEvents()).ToList();
            if (events.Count == 0)
            {
                return;
            }

            foreach (var domainEvent in events)
            {
                await (Task)Run.MakeGenericMethod(domainEvent.GetType()).Invoke(null, [domainEvent, services, ct])!;
            }
        }

        throw new InvalidOperationException("Événements de domaine en boucle : plus de 10 passes.");
    }

    private static IEnumerable<IRaisesDomainEvents> Raisers(DbContext context) =>
        context.ChangeTracker.Entries().Select(e => e.Entity).OfType<IRaisesDomainEvents>();

    private static async Task RunAsync<TEvent>(TEvent domainEvent, IServiceProvider services, CancellationToken ct)
        where TEvent : IDomainEvent
    {
        foreach (var handler in services.GetServices<IDomainEventHandler<TEvent>>())
        {
            await handler.Handle(domainEvent, ct);
        }
    }
}
