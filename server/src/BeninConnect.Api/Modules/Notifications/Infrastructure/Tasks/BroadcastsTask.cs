using BeninConnect.Modules.Notifications.Application;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.ScheduledTasks;

namespace BeninConnect.Modules.Notifications.Infrastructure.Tasks;

/// <summary>Notifications à tous les membres (publications du compte officiel), par vagues.</summary>
public sealed class BroadcastsTask(Broadcasts broadcasts, BroadcastSettings settings) : IScheduledTask
{
    public bool Enabled => true;

    public async Task<string> RunAsync(ScheduledTaskRun run, CancellationToken ct) =>
        $"{await broadcasts.SendWaveAsync(Math.Max(1, settings.WaveSize), ct)} membre(s) notifié(s).";
}
