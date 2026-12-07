using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Modules.Notifications.Domain;
using BeninConnect.Modules.Notifications.Infrastructure.Persistence;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Infrastructure.Outbox;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.TestHost;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using BeninConnect.Modules.Media.Contracts.Events;
using BeninConnect.Modules.Notifications.Domain.Notifications;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.IntegrationEvents;
using BeninConnect.Shared.Application.ScheduledTasks;

namespace BeninConnect.Api.Tests;

/// <summary>API avec deux abonnés de test : l'un échoue une fois, l'autre compte ses passages.</summary>
public sealed class OutboxApiFactory : ApiFactory
{
    protected override void Configure(IWebHostBuilder builder) =>
        builder.ConfigureTestServices(s =>
        {
            s.AddScoped<IIntegrationEventHandler<AttachmentsReleased>, FlakyHandler>();
            s.AddScoped<IIntegrationEventHandler<AttachmentsReleased>, CountingHandler>();
        });

    /// <summary>Échoue au premier passage pour chaque fichier, réussit ensuite.</summary>
    public sealed class FlakyHandler : IIntegrationEventHandler<AttachmentsReleased>
    {
        public static readonly System.Collections.Concurrent.ConcurrentDictionary<string, int> Calls = new();

        public Task Handle(AttachmentsReleased e, CancellationToken ct) =>
            Calls.AddOrUpdate(e.Names[0], 1, (_, n) => n + 1) == 1 ? throw new InvalidOperationException("panne simulée") : Task.CompletedTask;
    }

    public sealed class CountingHandler : IIntegrationEventHandler<AttachmentsReleased>
    {
        public static readonly System.Collections.Concurrent.ConcurrentDictionary<string, int> Calls = new();

        public Task Handle(AttachmentsReleased e, CancellationToken ct)
        {
            Calls.AddOrUpdate(e.Names[0], 1, (_, n) => n + 1);
            return Task.CompletedTask;
        }
    }
}

public sealed class OutboxTests(OutboxApiFactory factory) : IClassFixture<OutboxApiFactory>
{
    private static async Task<OutboxMessage> FindAsync(OutboxDbContext db, string name) =>
        (await db.Messages.AsNoTracking().Where(m => m.Type == typeof(AttachmentsReleased).FullName).ToListAsync()).Single(m => m.Payload.Contains(name));

    [Fact]
    public async Task A_failing_subscriber_is_retried_without_replaying_the_others()
    {
        var name = $"{Guid.NewGuid():N}.pdf";
        using (var scope = factory.Services.CreateScope())
        {
            await scope.ServiceProvider.GetRequiredService<IEventBus>().PublishAsync(new AttachmentsReleased([name]), CancellationToken.None);
        }

        Assert.Equal(1, OutboxApiFactory.FlakyHandler.Calls[name]);
        Assert.Equal(1, OutboxApiFactory.CountingHandler.Calls[name]);

        using (var scope = factory.Services.CreateScope())
        {
            var db = scope.ServiceProvider.GetRequiredService<OutboxDbContext>();
            var message = await FindAsync(db, name);
            Assert.Null(message.ProcessedAt);
            Assert.Equal(1, message.Attempts);
            Assert.Contains("FlakyHandler", message.LastError);

            // Délai de reprise écoulé
            await db.Messages.Where(m => m.Id == message.Id).ExecuteUpdateAsync(s => s.SetProperty(m => m.NextAttemptAt, DateTimeOffset.UtcNow.AddSeconds(-1)));
        }

        using (var scope = factory.Services.CreateScope())
        {
            var task = scope.ServiceProvider.GetRequiredKeyedService<IScheduledTask>(OutboxTasks.Dispatch);
            await task.RunAsync(new ScheduledTaskRun(Manual: true), CancellationToken.None);
        }

        Assert.Equal(2, OutboxApiFactory.FlakyHandler.Calls[name]);
        Assert.Equal(1, OutboxApiFactory.CountingHandler.Calls[name]); // déjà passé : pas rejoué
        using (var scope = factory.Services.CreateScope())
        {
            var message = await FindAsync(scope.ServiceProvider.GetRequiredService<OutboxDbContext>(), name);
            Assert.NotNull(message.ProcessedAt);
        }
    }

    /// <summary>Lot ouvert : l'événement est écrit au commit du module (même transaction) et distribué à la fin seulement.</summary>
    [Fact]
    public async Task An_event_published_before_saving_is_written_in_the_module_transaction()
    {
        var name = $"{Guid.NewGuid():N}.pdf";
        using (var scope = factory.Services.CreateScope())
        {
            var batch = scope.ServiceProvider.GetRequiredService<IEventBatch>();
            Assert.True(batch.Open());
            await scope.ServiceProvider.GetRequiredService<IEventBus>().PublishAsync(new AttachmentsReleased([name]), CancellationToken.None);
            Assert.False(OutboxApiFactory.CountingHandler.Calls.ContainsKey(name)); // pas encore distribué

            var notifications = scope.ServiceProvider.GetRequiredService<NotificationsDbContext>();
            notifications.Notifications.Add(Notification.Create(Guid.NewGuid(), Guid.NewGuid(), NotificationCategory.Social, "Test", "Outbox", DateTimeOffset.UtcNow));
            await notifications.SaveChangesAsync();

            using (var check = factory.Services.CreateScope())
            {
                var stored = await FindAsync(check.ServiceProvider.GetRequiredService<OutboxDbContext>(), name);
                Assert.Null(stored.ProcessedAt);
            }

            await batch.CompleteAsync(CancellationToken.None);
        }

        Assert.Equal(1, OutboxApiFactory.CountingHandler.Calls[name]);
    }

    /// <summary>Transaction annulée puis requête en échec : ni ligne dans l'outbox, ni distribution.</summary>
    [Fact]
    public async Task An_event_is_dropped_with_its_rolled_back_transaction()
    {
        var name = $"{Guid.NewGuid():N}.pdf";
        using (var scope = factory.Services.CreateScope())
        {
            var batch = scope.ServiceProvider.GetRequiredService<IEventBatch>();
            Assert.True(batch.Open());
            await scope.ServiceProvider.GetRequiredService<IEventBus>().PublishAsync(new AttachmentsReleased([name]), CancellationToken.None);

            var notifications = scope.ServiceProvider.GetRequiredService<NotificationsDbContext>();
            await notifications.Database.CreateExecutionStrategy().ExecuteAsync(async () =>
            {
                await using var transaction = await notifications.Database.BeginTransactionAsync();
                notifications.Notifications.Add(Notification.Create(Guid.NewGuid(), Guid.NewGuid(), NotificationCategory.Social, "Test", "Outbox", DateTimeOffset.UtcNow));
                await notifications.SaveChangesAsync();
                await transaction.RollbackAsync();
            });

            await batch.AbandonAsync(CancellationToken.None);
        }

        Assert.False(OutboxApiFactory.CountingHandler.Calls.ContainsKey(name));
        using (var scope = factory.Services.CreateScope())
        {
            var db = scope.ServiceProvider.GetRequiredService<OutboxDbContext>();
            var found = (await db.Messages.AsNoTracking().Where(m => m.Type == typeof(AttachmentsReleased).FullName).ToListAsync()).Any(m => m.Payload.Contains(name));
            Assert.False(found);
        }
    }

    /// <summary>Outbox:StrictOrdering (tests) : un événement publié après le dernier enregistrement fait échouer la requête.</summary>
    [Fact]
    public async Task An_event_published_after_the_last_save_is_refused()
    {
        var name = $"{Guid.NewGuid():N}.pdf";
        using var scope = factory.Services.CreateScope();
        var batch = scope.ServiceProvider.GetRequiredService<IEventBatch>();
        Assert.True(batch.Open());
        var notifications = scope.ServiceProvider.GetRequiredService<NotificationsDbContext>();
        notifications.Notifications.Add(Notification.Create(Guid.NewGuid(), Guid.NewGuid(), NotificationCategory.Social, "Test", "Outbox", DateTimeOffset.UtcNow));
        await notifications.SaveChangesAsync();
        await scope.ServiceProvider.GetRequiredService<IEventBus>().PublishAsync(new AttachmentsReleased([name]), CancellationToken.None);

        var error = await Assert.ThrowsAsync<InvalidOperationException>(() => batch.CompleteAsync(CancellationToken.None));
        Assert.Contains(nameof(AttachmentsReleased), error.Message);
        await batch.AbandonAsync(CancellationToken.None);
    }

    /// <summary>Compensation (requête en échec) : distribuée tout de suite, même si le lot de la requête est abandonné.</summary>
    [Fact]
    public async Task A_compensation_is_delivered_even_when_the_request_fails()
    {
        var name = $"{Guid.NewGuid():N}.pdf";
        using (var scope = factory.Services.CreateScope())
        {
            var batch = scope.ServiceProvider.GetRequiredService<IEventBatch>();
            Assert.True(batch.Open());
            await scope.ServiceProvider.GetRequiredService<IEventBus>().PublishNowAsync(new AttachmentsReleased([name]), CancellationToken.None);
            await batch.AbandonAsync(CancellationToken.None);
        }

        Assert.Equal(1, OutboxApiFactory.CountingHandler.Calls[name]);
    }

    /// <summary>Écritures directes groupées (InTransactionAsync) : l'événement publié avant part dans leur transaction.</summary>
    [Fact]
    public async Task An_event_published_before_a_transaction_is_written_with_it()
    {
        var name = $"{Guid.NewGuid():N}.pdf";
        using (var scope = factory.Services.CreateScope())
        {
            var batch = scope.ServiceProvider.GetRequiredService<IEventBatch>();
            Assert.True(batch.Open());
            await scope.ServiceProvider.GetRequiredService<IEventBus>().PublishAsync(new AttachmentsReleased([name]), CancellationToken.None);

            var notifications = scope.ServiceProvider.GetRequiredService<NotificationsDbContext>();
            var nobody = Guid.NewGuid();
            await notifications.InTransactionAsync(() => notifications.Notifications.Where(n => n.UserId == nobody).ExecuteDeleteAsync(), CancellationToken.None);

            using (var check = factory.Services.CreateScope())
            {
                Assert.Null((await FindAsync(check.ServiceProvider.GetRequiredService<OutboxDbContext>(), name)).ProcessedAt);
            }

            await batch.CompleteAsync(CancellationToken.None);
        }

        Assert.Equal(1, OutboxApiFactory.CountingHandler.Calls[name]);
    }

    [Fact]
    public void Retries_wait_longer_each_time()
    {
        var now = new DateTimeOffset(2026, 12, 3, 12, 0, 0, TimeSpan.Zero);
        var message = OutboxMessage.Create(typeof(AttachmentsReleased), "{}", now);
        Assert.Equal(now + OutboxMessage.Grace, message.NextAttemptAt!.Value);

        message.Complete(["panne"], now);
        Assert.Equal(now.AddMinutes(1), message.NextAttemptAt!.Value);
        message.Complete(["panne"], now);
        Assert.Equal(now.AddMinutes(2), message.NextAttemptAt!.Value);
        message.Complete(["panne"], now);
        Assert.Equal(now.AddMinutes(4), message.NextAttemptAt!.Value);

        message.Complete([], now);
        Assert.Equal(now, message.ProcessedAt!.Value);
        Assert.Null(message.NextAttemptAt);
    }
}
