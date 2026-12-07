using BeninConnect.BackgroundJobs.Scheduling;
using BeninConnect.Shared.Application;
using BeninConnect.BackgroundJobs.Scheduling.Dtos;

namespace BeninConnect.BackgroundJobs.Jobs;

public sealed class OutboxDispatchJob : IBackgroundJob
{
    public string Key => OutboxTasks.Dispatch;
    public string Name => "Reprise des événements";
    public string Module => "Noyau";
    public string Description => "Relance les abonnés en échec (notifications, nettoyages…) avec un délai croissant, 10 essais au plus ; purge les événements traités depuis 7 jours.";
    public JobSchedule Schedule { get; } = JobSchedule.Every(TimeSpan.FromMinutes(1));
}
