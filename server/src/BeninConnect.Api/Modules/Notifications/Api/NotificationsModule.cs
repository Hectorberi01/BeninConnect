using BeninConnect.Modules.Notifications.Application;
using BeninConnect.Modules.Notifications.Contracts;
using BeninConnect.Modules.Notifications.Domain;
using BeninConnect.Modules.Notifications.Infrastructure;
using BeninConnect.Modules.Notifications.Infrastructure.Persistence;
using BeninConnect.Shared.Api;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Infrastructure;
using BeninConnect.Modules.Notifications.Application.Commands;
using BeninConnect.Modules.Notifications.Application.Notifications;
using BeninConnect.Modules.Notifications.Application.Push;
using BeninConnect.Modules.Notifications.Application.Queries;
using BeninConnect.Modules.Notifications.Domain.Notifications;
using BeninConnect.Modules.Notifications.Infrastructure.PushInfrastructure;
using BeninConnect.Modules.Notifications.Infrastructure.Tasks;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;
using BeninConnect.Shared.Application.ScheduledTasks;

namespace BeninConnect.Modules.Notifications.Api;

public sealed class NotificationsModule : IModule
{
    public string Name => "Notifications";

    public void AddServices(WebApplicationBuilder builder)
    {
        var services = builder.Services;
        services.AddModuleDbContext<NotificationsDbContext>(builder.Configuration, Name, NotificationsDbContext.SchemaName);
        services.AddScoped<INotificationsDb>(sp => sp.GetRequiredService<NotificationsDbContext>());
        services.AddScoped<NotificationsModuleService>();
        services.AddScoped<INotificationsModule>(sp => sp.GetRequiredService<NotificationsModuleService>());
        services.AddScoped<IModuleStatistics>(sp => sp.GetRequiredService<NotificationsModuleService>());
        services.AddModuleHandlers("BeninConnect.Modules.Notifications");
        services.AddScoped<IMemberReferences, NotificationsMemberReferences>();
        services.AddSingleton(builder.Configuration.GetSection(NotificationRetention.Section).Get<NotificationRetention>() ?? new NotificationRetention());
        services.AddKeyedScoped<IScheduledTask, NotificationsPurgeTask>(NotificationsTasks.Purge);
        services.AddSingleton(builder.Configuration.GetSection(BroadcastSettings.Section).Get<BroadcastSettings>() ?? new BroadcastSettings());
        services.AddScoped<Broadcasts>();
        services.AddKeyedScoped<IScheduledTask, BroadcastsTask>(NotificationsTasks.Broadcasts);

        // Notifications push : file en mémoire + envoi en arrière-plan (Expo pour l'app Expo, FCM pour l'app Flutter)
        var push = builder.Configuration.GetSection(PushSettings.Section).Get<PushSettings>() ?? new PushSettings();
        services.AddSingleton(push);
        services.AddSingleton<ChannelPushQueue>();
        services.AddSingleton<IPushQueue>(sp => sp.GetRequiredService<ChannelPushQueue>());
        services.AddHostedService<PushDispatcher>();
        services.AddScoped<PushComposer>();
        if (push.IsExpo)
        {
            // Jetons Expo (app Expo) par Expo, jetons Firebase (app Flutter) par FCM.
            services.AddHttpClient<ExpoPushSender>(c =>
            {
                c.BaseAddress = new Uri(ExpoPushSender.BaseAddress);
                c.Timeout = TimeSpan.FromSeconds(15);
            });
            services.AddHttpClient<FcmPushSender>(c =>
            {
                c.BaseAddress = new Uri(FcmPushSender.BaseAddress);
                c.Timeout = TimeSpan.FromSeconds(15);
            });
            services.AddHttpClient(GoogleAccessTokenProvider.ClientName, c => c.Timeout = TimeSpan.FromSeconds(15));
            services.AddSingleton<GoogleAccessTokenProvider>();
            services.AddScoped<IPushSender, RoutingPushSender>();
        }
        else
        {
            services.AddScoped<IPushSender, LogPushSender>();
        }
    }

    public void MapEndpoints(IEndpointRouteBuilder app)
    {
        var notifications = app.MapGroup("/api/notifications").WithTags("Notifications").RequireAuthorization();
        notifications.MapGet("", (NotificationCategory? category, ISender s, CancellationToken ct) => s.Send(new GetNotificationsQuery(category), ct));
        notifications.MapGet("/unread-count", (ISender s, CancellationToken ct) => s.Send(new GetUnreadNotificationCountQuery(), ct));
        notifications.MapPost("/{id:guid}/read", (Guid id, ISender s, CancellationToken ct) => s.Send(new MarkNotificationReadCommand(id), ct));
        notifications.MapPost("/read-all", (ISender s, CancellationToken ct) => s.Send(new MarkAllNotificationsReadCommand(), ct));
        notifications.MapDelete("/{id:guid}", (Guid id, ISender s, CancellationToken ct) => s.Send(new DeleteNotificationCommand(id), ct));
        notifications.MapDelete("", (NotificationCategory? category, ISender s, CancellationToken ct) => s.Send(new ClearNotificationsCommand(category), ct));

        // Téléphone du membre : enregistré après la connexion et à chaque changement de réglages, retiré à la déconnexion.
        notifications.MapPost("/devices", async (RegisterPushDeviceCommand c, ISender s, CancellationToken ct) =>
        {
            await s.Send(c, ct);
            return Results.NoContent();
        });
        notifications.MapPost("/devices/unregister", async (UnregisterPushDeviceCommand c, ISender s, CancellationToken ct) =>
        {
            await s.Send(c, ct);
            return Results.NoContent();
        });
    }
}
