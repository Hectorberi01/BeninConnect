using BeninConnect.Shared.Application;
using BeninConnect.Modules.Administration.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Administration.Application.Queries;

/// <summary>Page Système de la console : version, base, médias, volumes par table.</summary>
public sealed record GetSystemInfoQuery : IQuery<SystemInfoDto>;
