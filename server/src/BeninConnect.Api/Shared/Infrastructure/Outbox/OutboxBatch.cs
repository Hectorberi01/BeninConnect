using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;
using BeninConnect.Shared.Application.IntegrationEvents;
using BeninConnect.Shared.Infrastructure.Outbox.Dtos;

namespace BeninConnect.Shared.Infrastructure.Outbox;

/// <summary>Événements d'une requête (scope) : en attente, en cours d'écriture dans une transaction, puis écrits.</summary>
public sealed class OutboxBatch(
    OutboxDbContext outbox, OutboxDatabase database, OutboxOrdering ordering, IServiceProvider services, TimeProvider clock, ILogger<OutboxBatch> log)
    : IEventBatch
{
    private readonly List<(OutboxMessage Message, IIntegrationEvent Event)> _pending = [];
    private readonly List<(OutboxMessage Message, IIntegrationEvent Event)> _inserting = [];
    private readonly List<(OutboxMessage Message, IIntegrationEvent Event)> _written = [];
    private bool _saved;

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
        _saved = false;
        return true;
    }

    /// <summary>Un module de la même base vient d'enregistrer : ce qui sera publié ensuite doit l'être avant un autre enregistrement.</summary>
    public void MarkSaved(DbContext context)
    {
        if (IsOpen && context is not OutboxDbContext && context.Database.GetConnectionString() == database.ConnectionString)
        {
            _saved = true;
        }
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
        CheckOrdering();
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

    /// <summary>Publication après le dernier enregistrement : hors transaction, perdue si le processus s'arrête avant la fin de la requête.</summary>
    private void CheckOrdering()
    {
        if (!_saved || _pending.Count == 0)
        {
            return;
        }

        var names = string.Join(", ", _pending.Select(p => p.Event.GetType().Name).Distinct());
        _saved = false;
        if (ordering.Strict)
        {
            throw new InvalidOperationException($"Événement(s) publié(s) après le dernier enregistrement : {names}. Publiez avant SaveChangesAsync.");
        }

        log.LogWarning("Événement(s) publié(s) après le dernier enregistrement, hors transaction : {Events}", names);
    }

    public async Task AbandonAsync(CancellationToken ct)
    {
        IsOpen = false;
        var written = _written.ToList();
        _pending.Clear();
        _inserting.Clear();
        _written.Clear();
        if (written.Count == 0)
        {
            return;
        }

        // Déjà validés en base (ex. essai raté compté puis exception) : distribués maintenant, dans un scope neuf,
        // car celui de la requête peut contenir des changements non enregistrés. En cas d'échec, outbox.dispatch reprend.
        await using var scope = services.CreateAsyncScope();
        var outboxDb = scope.ServiceProvider.GetRequiredService<OutboxDbContext>();
        foreach (var (message, integrationEvent) in written)
        {
            OutboxMessage? row = null;
            await TryAsync(async () => row = await outboxDb.Messages.FirstOrDefaultAsync(m => m.Id == message.Id, ct));
            if (row is null)
            {
                continue;
            }

            var errors = await OutboxDispatch.DeliverAsync(row, integrationEvent, scope.ServiceProvider, log, ct);
            row.Complete(errors, clock.GetUtcNow());
            await TryAsync(() => outboxDb.SaveChangesAsync(ct));
        }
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
