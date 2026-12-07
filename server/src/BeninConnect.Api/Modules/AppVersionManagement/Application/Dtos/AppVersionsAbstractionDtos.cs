using BeninConnect.Modules.AppVersionManagement.Domain;

namespace BeninConnect.Modules.AppVersionManagement.Application.Dtos;

/// <summary>Version de référence d'une plateforme (enregistrée ou par défaut).</summary>
public sealed record ReleaseInfo(string Platform, string? LatestVersion, string? MinimumSupportedVersion, string StoreUrl, DateTimeOffset? UpdatedAt, string? UpdatedBy)
{
    public UpdateStatus StatusOf(string version) => VersionRules.StatusOf(version, LatestVersion, MinimumSupportedVersion);

    /// <summary>Version à installer : la dernière, sinon le minimum.</summary>
    public string? Target => LatestVersion ?? MinimumSupportedVersion;
}
