namespace BeninConnect.Modules.AppVersionManagement.Application.Dtos;

/// <summary>Réponse à l'application : Status UP_TO_DATE, UPDATE_AVAILABLE, UPDATE_REQUIRED ou UNKNOWN.</summary>
public sealed record AppVersionStatusDto(
    string CurrentVersion, string? LatestVersion, string? MinimumSupportedVersion, string Status, bool ForceUpdate, string StoreUrl);
