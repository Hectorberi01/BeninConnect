using BeninConnect.Modules.Editorial.Application;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Editorial.Application.Abstractions;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.ScheduledTasks;

namespace BeninConnect.Modules.Editorial.Infrastructure.Tasks;

/// <summary>Collecte des sources (flux RSS / Atom).</summary>
public sealed class EditorialCollectTask(EditorialCollector collector, EditorialSettings settings) : IScheduledTask
{
    public bool Enabled => settings.Enabled;

    public async Task<string> RunAsync(ScheduledTaskRun run, CancellationToken ct) =>
        $"{await collector.CollectAsync(ct)} contenu(s) collecté(s).";
}
