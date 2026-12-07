using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Administration.Application.AdminExports;
using BeninConnect.Modules.Administration.Application.Dtos;
using BeninConnect.Modules.Administration.Application.Queries;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Administration.Application;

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
