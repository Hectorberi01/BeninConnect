using BeninConnect.Shared.Application;
using BeninConnect.Shared.Application.Dtos;

namespace BeninConnect.Modules.Administration.Application.Dtos;

/// <summary>Informations sur le processus, fixées au démarrage par la racine de composition.</summary>
public sealed record RuntimeInfo(string Version, string Environment, string Runtime, DateTimeOffset StartedAt, bool CanResetDemo);

public sealed record SystemInfoDto(
    string Version, string Environment, string Runtime, DateTimeOffset StartedAt, string Uptime, bool DatabaseOnline,
    string Database, long MediaFiles, long MediaBytes, IReadOnlyList<LabelCount> Tables, bool CanResetDemo);
