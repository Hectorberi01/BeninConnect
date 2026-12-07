using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.ScheduledTasks;

namespace BeninConnect.Shared.Infrastructure.Outbox;

/// <summary>Reprise des événements non distribués (abonné en échec, API arrêtée), purge des messages traités depuis 7 jours.</summary>
public sealed class OutboxDispatchTask(OutboxDbContext db, IServiceScopeFactory scopes, TimeProvider clock, ILogger<OutboxDispatchTask> log)
    : IScheduledTask
{
    private const int Batch = 100;

    public bool Enabled => true;

    public async Task<string> RunAsync(ScheduledTaskRun run, CancellationToken ct)
    {
        var now = clock.GetUtcNow();
        var due = await db.Messages
            .Where(m => m.ProcessedAt == null && m.NextAttemptAt <= now && m.Attempts < OutboxMessage.MaxAttempts)
            .OrderBy(m => m.OccurredAt).Take(Batch).ToListAsync(ct);

        var delivered = 0;
        foreach (var message in due)
        {
            List<string> errors;
            if (OutboxDispatch.Deserialize(message) is not { } integrationEvent)
            {
                errors = [$"Type d'événement inconnu : {message.Type}"];
            }
            else
            {
                // Un scope par message : DbContexts propres pour les abonnés
                await using var scope = scopes.CreateAsyncScope();
                errors = await OutboxDispatch.DeliverAsync(message, integrationEvent, scope.ServiceProvider, log, ct);
            }

            message.Complete(errors, clock.GetUtcNow());
            await db.SaveChangesAsync(ct);
            delivered += errors.Count == 0 ? 1 : 0;
        }

        var purged = await db.Messages.Where(m => m.ProcessedAt != null && m.ProcessedAt < now.AddDays(-7)).ExecuteDeleteAsync(ct);
        var abandoned = await db.Messages.CountAsync(m => m.ProcessedAt == null && m.Attempts >= OutboxMessage.MaxAttempts, ct);
        return $"{delivered} événement(s) distribué(s), {due.Count - delivered} en échec (nouvel essai plus tard), "
               + $"{abandoned} abandonné(s) après {OutboxMessage.MaxAttempts} essais, {purged} purgé(s).";
    }
}
