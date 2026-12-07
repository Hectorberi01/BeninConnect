using BeninConnect.Modules.Editorial.Application;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Editorial.Application.Abstractions;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.ScheduledTasks;

namespace BeninConnect.Modules.Editorial.Infrastructure.Tasks;

/// <summary>Rédaction des brouillons par le LLM.</summary>
public sealed class EditorialDraftTask(EditorialDrafter drafter, EditorialSettings settings) : IScheduledTask
{
    public bool Enabled => settings.Enabled;

    public async Task<string> RunAsync(ScheduledTaskRun run, CancellationToken ct)
    {
        var (drafted, skipped) = await drafter.DraftAsync(ct);
        return $"{drafted} brouillon(s) rédigé(s), {skipped} ignoré(s).";
    }
}
