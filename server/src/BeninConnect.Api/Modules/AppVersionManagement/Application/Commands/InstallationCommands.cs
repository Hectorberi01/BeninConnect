using BeninConnect.Shared.Application;
using BeninConnect.Modules.AppVersionManagement.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.AppVersionManagement.Application.Commands;

/// <summary>
/// Version installée, envoyée au démarrage, après connexion et au retour au premier plan. Le membre vient du jeton,
/// jamais du corps de la requête ; un appel anonyme est accepté (avant connexion).
/// </summary>
public sealed record ReportInstallationCommand(
    Guid InstallationId, string? AppCode, string Platform, string Version, string? BuildNumber, string? OsVersion, string? PushToken)
    : ICommand<AppVersionStatusDto>;
