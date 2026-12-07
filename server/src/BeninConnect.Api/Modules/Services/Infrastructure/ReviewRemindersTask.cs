using BeninConnect.Modules.Services.Application;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Services.Application.Background;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.ScheduledTasks;

namespace BeninConnect.Modules.Services.Infrastructure;

/// <summary>Rappels d'avis aux demandeurs dont la prestation est terminée.</summary>
public sealed class ReviewRemindersTask(ReviewReminders reminders) : IScheduledTask
{
    public bool Enabled => true;

    public async Task<string> RunAsync(ScheduledTaskRun run, CancellationToken ct) =>
        $"{await reminders.SendAsync(ct)} rappel(s) d'avis envoyé(s).";
}
