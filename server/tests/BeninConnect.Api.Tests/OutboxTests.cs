using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Infrastructure.Outbox;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.TestHost;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;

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
