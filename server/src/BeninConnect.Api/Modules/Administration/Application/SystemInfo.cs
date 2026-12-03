using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Administration.Application;

/// <summary>Informations sur le processus, fixées au démarrage par la racine de composition.</summary>
public sealed record RuntimeInfo(string Version, string Environment, string Runtime, DateTimeOffset StartedAt, bool CanResetDemo);

public sealed record SystemInfoDto(
    string Version, string Environment, string Runtime, DateTimeOffset StartedAt, string Uptime, bool DatabaseOnline,
    string Database, long MediaFiles, long MediaBytes, IReadOnlyList<LabelCount> Tables, bool CanResetDemo);

/// <summary>Page Système de la console : version, base, médias, volumes par table.</summary>
public sealed record GetSystemInfoQuery : IQuery<SystemInfoDto>;

public sealed class GetSystemInfoHandler(IDatabaseStatus database, IMediaModule media, TableCounts tables, RuntimeInfo runtime, TimeProvider clock)
    : IRequestHandler<GetSystemInfoQuery, SystemInfoDto>
{
    public async Task<SystemInfoDto> Handle(GetSystemInfoQuery request, CancellationToken ct)
    {
        var online = await database.CanConnectAsync(ct);
        var usage = await media.UsageAsync(ct);
        var uptime = clock.GetUtcNow() - runtime.StartedAt;
        return new SystemInfoDto(
            runtime.Version,
            runtime.Environment,
            runtime.Runtime,
            runtime.StartedAt,
            $"{(int)uptime.TotalDays} j {uptime.Hours} h {uptime.Minutes} min",
            online,
            $"PostgreSQL · {database.DatabaseName}",
            usage.Files,
            usage.Bytes,
            online ? await tables.CountAsync(ct) : [],
            runtime.CanResetDemo);
    }
}
