using BeninConnect.Modules.Voyages.Application;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Voyages.Infrastructure;

/// <summary>Cycle de vie des trajets : rappels avant départ, trajets partis, annonces des membres suspendus.</summary>
public sealed class TripLifecycleTask(TripLifecycle lifecycle) : IScheduledTask
{
    public bool Enabled => true;

    public async Task<string> RunAsync(ScheduledTaskRun run, CancellationToken ct) =>
        $"{await lifecycle.RunAsync(ct)} trajet(s) mis à jour.";
}
