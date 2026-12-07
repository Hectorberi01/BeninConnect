using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore.Metadata;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.ScheduledTasks;

namespace BeninConnect.Host.AppReview;

/// <summary>Mode Review : remise à zéro quotidienne des données (contenus créés par les testeurs effacés).</summary>
public sealed class ReviewResetTask(IDemoDataReset reset, IConfiguration config) : IScheduledTask
{
    public bool Enabled => TimeOnly.TryParse(config.GetSection(ReviewSettings.Section).Get<ReviewSettings>()?.ResetDailyAtUtc, out _);

    public async Task<string> RunAsync(ScheduledTaskRun run, CancellationToken ct)
    {
        await reset.ResetAsync(ct);
        return "Données de démonstration remises à zéro.";
    }
}
