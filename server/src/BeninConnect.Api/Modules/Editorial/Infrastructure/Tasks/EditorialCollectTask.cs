using BeninConnect.Modules.Editorial.Application;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Editorial.Infrastructure;

/// <summary>Collecte des sources (flux RSS / Atom).</summary>
public sealed class EditorialCollectTask(EditorialCollector collector, EditorialSettings settings) : IScheduledTask
{
    public bool Enabled => settings.Enabled;

    public async Task<string> RunAsync(ScheduledTaskRun run, CancellationToken ct) =>
        $"{await collector.CollectAsync(ct)} contenu(s) collecté(s).";
}
