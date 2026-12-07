using BeninConnect.Shared.Application;
using BeninConnect.Modules.Administration.Application.Dtos;
using BeninConnect.Modules.Administration.Application.Queries;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Administration.Application.AdminBackups.Handlers;

public sealed class GetBackupsHandler(IBackupStore store, IBackupMirror mirror, BackupSettings settings, BackupScheduleState schedule) : IRequestHandler<GetBackupsQuery, BackupOverviewDto>
{
    public async Task<BackupOverviewDto> Handle(GetBackupsQuery request, CancellationToken ct)
    {
        var overview = await store.GetOverviewAsync(ct) with
        {
            Schedule = new BackupScheduleDto(settings.Automatic, settings.DailyAtUtc.ToString("HH:mm"), settings.KeepDays, settings.KeepWeeks,
                settings.KeepMonths, schedule.LastRunAt, schedule.LastError)
        };
        if (!mirror.Enabled)
        {
            return overview;
        }

        var offsite = await mirror.GetStatusAsync(overview.Files, ct);
        var copied = offsite.Remote.Select(r => (r.Kind, r.Name)).ToHashSet();
        return overview with
        {
            Files = overview.Files.Select(f => f with { Offsite = copied.Contains((f.Kind, f.Name)) }).ToList(),
            Offsite = offsite
        };
    }
}
