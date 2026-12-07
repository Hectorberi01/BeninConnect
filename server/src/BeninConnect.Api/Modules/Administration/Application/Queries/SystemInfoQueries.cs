using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Administration.Application;

/// <summary>Page Système de la console : version, base, médias, volumes par table.</summary>
public sealed record GetSystemInfoQuery : IQuery<SystemInfoDto>;
