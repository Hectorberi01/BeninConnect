using System.Threading.Channels;
using BeninConnect.Modules.Notifications.Application;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;
using BeninConnect.Modules.Notifications.Application.Push;

namespace BeninConnect.Modules.Notifications.Infrastructure.PushInfrastructure;

public sealed class PushDispatcher(ChannelPushQueue queue, IServiceScopeFactory scopes, ILogger<PushDispatcher> logger) : BackgroundService
{
    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        await foreach (var request in queue.Reader.ReadAllAsync(stoppingToken))
        {
            try
            {
                using var scope = scopes.CreateScope();
                await scope.ServiceProvider.GetRequiredService<PushComposer>().SendAsync(request, stoppingToken);
            }
            catch (Exception e) when (e is not OperationCanceledException)
            {
                logger.LogError(e, "Notification push {NotificationId} non envoyée", request.NotificationId);
            }
        }
    }
}
