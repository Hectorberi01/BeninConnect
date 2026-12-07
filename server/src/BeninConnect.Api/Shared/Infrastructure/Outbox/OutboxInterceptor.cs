using System.Data.Common;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Diagnostics;
using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.Extensions.DependencyInjection;

namespace BeninConnect.Shared.Infrastructure.Outbox;

/// <summary>
/// Écrit les événements en attente dans outbox.messages juste avant le commit d'un module sur la même base :
/// l'agrégat et ses événements sont enregistrés ensemble ou pas du tout.
/// </summary>
public sealed class OutboxInterceptor : ISaveChangesInterceptor, IDbTransactionInterceptor
{
    public static readonly OutboxInterceptor Instance = new();

    private const string Insert =
        $"""
         INSERT INTO {OutboxDbContext.SchemaName}.messages ("Id", "Type", "Payload", "OccurredAt", "Attempts", "NextAttemptAt", "HandledBy")
         VALUES (@id, @type, CAST(@payload AS jsonb), @occurredAt, 0, @nextAttemptAt, ARRAY[]::text[])
         """;

    public async ValueTask<InterceptionResult<int>> SavingChangesAsync(DbContextEventData eventData, InterceptionResult<int> result, CancellationToken ct = default)
    {
        if (eventData.Context is not { } context || BatchOf(context) is not { } batch)
        {
            return result;
        }

        // Événements de domaine : traités avant l'enregistrement, leurs publications partent dans la même transaction
        if (DomainEventDispatch.HasEvents(context))
        {
            if (batch.Open())
            {
                batch.OpenedBy = context;
            }

            await DomainEventDispatch.DispatchAsync(context, ScopeOf(context)!, ct);
        }

        // Une seule instruction n'ouvre pas de transaction : on en force une pour que le commit passe par ici
        if (batch.HasPendingFor(context))
        {
            context.Database.AutoTransactionBehavior = AutoTransactionBehavior.Always;
        }

        return result;
    }

    public async ValueTask<int> SavedChangesAsync(SaveChangesCompletedEventData eventData, int result, CancellationToken ct = default)
    {
        Reset(eventData.Context);
        if (result > 0 && eventData.Context is { } saved)
        {
            BatchOf(saved)?.MarkSaved(saved);
        }

        if (BatchOf(eventData.Context) is { } batch && batch.OpenedBy == eventData.Context)
        {
            batch.OpenedBy = null;
            await batch.CompleteAsync(ct);
        }

        return result;
    }

    public async Task SaveChangesFailedAsync(DbContextErrorEventData eventData, CancellationToken ct = default)
    {
        Reset(eventData.Context);
        if (BatchOf(eventData.Context) is { } batch && batch.OpenedBy == eventData.Context)
        {
            batch.OpenedBy = null;
            await batch.AbandonAsync(CancellationToken.None);
        }
    }

    public async ValueTask<InterceptionResult> TransactionCommittingAsync(
        DbTransaction transaction, TransactionEventData eventData, InterceptionResult result, CancellationToken ct = default)
    {
        if (eventData.Context is not { } context || BatchOf(context) is not { } batch || !batch.HasPendingFor(context))
        {
            return result;
        }

        foreach (var message in batch.TakeForTransaction())
        {
            await using var command = transaction.Connection!.CreateCommand();
            command.Transaction = transaction;
            command.CommandText = Insert;
            Add(command, "id", message.Id);
            Add(command, "type", message.Type);
            Add(command, "payload", message.Payload);
            Add(command, "occurredAt", message.OccurredAt);
            Add(command, "nextAttemptAt", message.NextAttemptAt!.Value);
            await command.ExecuteNonQueryAsync(ct);
        }

        return result;
    }

    public Task TransactionCommittedAsync(DbTransaction transaction, TransactionEndEventData eventData, CancellationToken ct = default)
    {
        BatchOf(eventData.Context)?.Committed();
        return Task.CompletedTask;
    }

    public Task TransactionRolledBackAsync(DbTransaction transaction, TransactionEndEventData eventData, CancellationToken ct = default)
    {
        BatchOf(eventData.Context)?.RolledBack();
        return Task.CompletedTask;
    }

    public Task TransactionFailedAsync(DbTransaction transaction, TransactionErrorEventData eventData, CancellationToken ct = default)
    {
        BatchOf(eventData.Context)?.RolledBack();
        return Task.CompletedTask;
    }

    private static void Reset(DbContext? context)
    {
        if (context is not null)
        {
            context.Database.AutoTransactionBehavior = AutoTransactionBehavior.WhenNeeded;
        }
    }

    /// <summary>Lot de la requête, résolu dans le scope qui a créé le DbContext (aucun pour l'outbox elle-même).</summary>
    private static OutboxBatch? BatchOf(DbContext? context) =>
        context is null or OutboxDbContext ? null : ScopeOf(context)?.GetService<OutboxBatch>();

    private static IServiceProvider? ScopeOf(DbContext context) =>
        context.GetService<IDbContextOptions>().FindExtension<CoreOptionsExtension>()?.ApplicationServiceProvider;

    private static void Add(DbCommand command, string name, object value)
    {
        var parameter = command.CreateParameter();
        parameter.ParameterName = name;
        parameter.Value = value;
        command.Parameters.Add(parameter);
    }
}
