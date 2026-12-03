using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;

namespace BeninConnect.Shared.Infrastructure.Outbox;

/// <summary>Base de l'outbox : un module sur la même base écrit ses événements dans sa propre transaction.</summary>
public sealed record OutboxDatabase(string ConnectionString);

/// <summary>Événements d'une requête (scope) : en attente, en cours d'écriture dans une transaction, puis écrits.</summary>
public sealed class OutboxBatch(OutboxDbContext outbox, OutboxDatabase database, IServiceProvider services, TimeProvider clock, ILogger<OutboxBatch> log)
    : IEventBatch
{
    private readonly List<(OutboxMessage Message, IIntegrationEvent Event)> _pending = [];
    private readonly List<(OutboxMessage Message, IIntegrationEvent Event)> _inserting = [];
    private readonly List<(OutboxMessage Message, IIntegrationEvent Event)> _written = [];

    public bool IsOpen { get; private set; }

    /// <summary>DbContext qui a ouvert le lot faute de requête englobante (événements de domaine hors ISender).</summary>
    public DbContext? OpenedBy { get; set; }

    public bool Open()
    {
        if (IsOpen)
        {
            return false;
        }

        IsOpen = true;
        return true;
    }

    public void Add(OutboxMessage message, IIntegrationEvent integrationEvent) => _pending.Add((message, integrationEvent));

    public bool HasPendingFor(DbContext context) =>
        _pending.Count > 0 && context is not OutboxDbContext && context.Database.GetConnectionString() == database.ConnectionString;

    /// <summary>Messages à écrire dans la transaction qui se termine.</summary>
    public IReadOnlyList<OutboxMessage> TakeForTransaction()
    {
        _inserting.AddRange(_pending);
        _pending.Clear();
        return _inserting.Select(x => x.Message).ToList();
    }

    public void Committed()
    {
        _written.AddRange(_inserting);
        _inserting.Clear();
    }

    public void RolledBack()
    {
        _pending.InsertRange(0, _inserting);
        _inserting.Clear();
    }

    public async Task CompleteAsync(CancellationToken ct)
    {
        IsOpen = false;
        var written = _written.ToList();
        var pending = _pending.Concat(_inserting).ToList();
        _written.Clear();
        _pending.Clear();
        _inserting.Clear();

        foreach (var (message, integrationEvent) in written)
        {
            // Ligne écrite par le module : rechargée ici pour noter le résultat (xmin à jour)
            OutboxMessage? row = null;
            await TryAsync(async () => row = await outbox.Messages.FirstOrDefaultAsync(m => m.Id == message.Id, ct));
            await DeliverAsync(row ?? message, integrationEvent, row is not null, ct);
        }

        if (pending.Count > 0)
        {
            await StoreAndDeliverAsync(pending, ct);
        }
    }

    public void Abandon()
    {
        IsOpen = false;
        _pending.Clear();
        _inserting.Clear();
        _written.Clear(); // déjà en base : outbox.dispatch les distribuera
    }

    /// <summary>Événements sans transaction de module : écrits par l'outbox puis distribués.</summary>
    public async Task StoreAndDeliverAsync(IReadOnlyList<(OutboxMessage Message, IIntegrationEvent Event)> messages, CancellationToken ct)
    {
        foreach (var (message, _) in messages)
        {
            outbox.Messages.Add(message);
        }

        var stored = await TryAsync(() => outbox.SaveChangesAsync(ct));
        if (!stored)
        {
            foreach (var (message, integrationEvent) in messages)
            {
                outbox.Entry(message).State = EntityState.Detached;
                log.LogError("Outbox indisponible : {Event} distribué sans reprise possible", integrationEvent.GetType().Name);
            }
        }

        foreach (var (message, integrationEvent) in messages)
        {
            await DeliverAsync(message, integrationEvent, stored, ct);
        }
    }

    private async Task DeliverAsync(OutboxMessage message, IIntegrationEvent integrationEvent, bool tracked, CancellationToken ct)
    {
        var errors = await OutboxDispatch.DeliverAsync(message, integrationEvent, services, log, ct);
        if (tracked)
        {
            message.Complete(errors, clock.GetUtcNow());
            await TryAsync(() => outbox.SaveChangesAsync(ct));
        }
    }

    private async Task<bool> TryAsync(Func<Task> action)
    {
        try
        {
            await action();
            return true;
        }
        catch (Exception e) when (e is not OperationCanceledException)
        {
            log.LogError(e, "Outbox inaccessible");
            return false;
        }
    }
}
