using BeninConnect.Modules.Editorial.Application;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Editorial.Application.Abstractions;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.ScheduledTasks;

namespace BeninConnect.Modules.Editorial.Infrastructure.Tasks;

/// <summary>Publication des contenus validés dont l'heure est venue. Active seulement si Editorial:Enabled.</summary>
public sealed class EditorialPublishTask(EditorialPublisher publisher, EditorialSettings settings) : IScheduledTask
{
    public bool Enabled => settings.Enabled;

    public async Task<string> RunAsync(ScheduledTaskRun run, CancellationToken ct)
    {
        var (published, failed) = await publisher.PublishDueAsync(ct);
        return $"{published} publié(s), {failed} en échec.";
    }
}
