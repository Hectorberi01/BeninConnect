using BeninConnect.Shared.Application;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using BeninConnect.Shared.Application.IntegrationEvents;
using BeninConnect.Shared.Application.ScheduledTasks;
using BeninConnect.Shared.Infrastructure.Outbox.Dtos;

namespace BeninConnect.Shared.Infrastructure.Outbox;

public static class OutboxSetup
{
    /// <summary>IEventBus avec outbox (schéma « outbox »), lot par requête et tâche de reprise outbox.dispatch.</summary>
    public static IServiceCollection AddOutbox(this IServiceCollection services, IConfiguration config)
    {
        services.AddModuleDbContext<OutboxDbContext>(config, "Outbox", OutboxDbContext.SchemaName);
        services.AddSingleton(new OutboxDatabase(ModuleRegistration.ConnectionString(config, "Outbox")));
        services.AddSingleton(new OutboxOrdering(config.GetValue<bool>("Outbox:StrictOrdering")));
        services.AddScoped<OutboxBatch>();
        services.AddScoped<IEventBatch>(sp => sp.GetRequiredService<OutboxBatch>());
        services.AddScoped<IEventBus, OutboxEventBus>();
        services.AddKeyedScoped<IScheduledTask, OutboxDispatchTask>(OutboxTasks.Dispatch);
        return services;
    }
}
