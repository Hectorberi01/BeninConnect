using BeninConnect.Shared.Application;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;

namespace BeninConnect.Shared.Infrastructure.Outbox;

public static class OutboxSetup
{
    /// <summary>IEventBus avec outbox (schéma « outbox ») et tâche de reprise outbox.dispatch.</summary>
    public static IServiceCollection AddOutbox(this IServiceCollection services, IConfiguration config)
    {
        services.AddModuleDbContext<OutboxDbContext>(config, "Outbox", OutboxDbContext.SchemaName);
        services.AddScoped<IEventBus, OutboxEventBus>();
        services.AddKeyedScoped<IScheduledTask, OutboxDispatchTask>(OutboxTasks.Dispatch);
        return services;
    }
}
