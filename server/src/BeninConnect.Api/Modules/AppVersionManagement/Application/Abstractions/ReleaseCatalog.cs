using BeninConnect.Modules.AppVersionManagement.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.AppVersionManagement.Application.Dtos;

namespace BeninConnect.Modules.AppVersionManagement.Application.Abstractions;

/// <summary>Versions publiées par plateforme, avec le plancher commun MobileApp:MinimumVersion.</summary>
public sealed class ReleaseCatalog(IAppVersionsDb db, AppVersionSettings settings)
{
    public async Task<IReadOnlyDictionary<string, ReleaseInfo>> GetAsync(CancellationToken ct)
    {
        var saved = await db.Releases.AsNoTracking().Where(r => r.AppCode == settings.AppCode).ToListAsync(ct);
        var legacy = VersionRules.IsVersion(settings.LegacyMinimumVersion?.Trim()) ? settings.LegacyMinimumVersion!.Trim() : null;
        return VersionRules.Platforms.ToDictionary(p => p, p => saved.FirstOrDefault(r => r.Platform == p) is { } r
            ? new ReleaseInfo(p, r.LatestVersion, Highest(r.MinimumSupportedVersion, legacy), r.StoreUrl, r.UpdatedAt, r.UpdatedBy)
            : new ReleaseInfo(p, null, legacy, settings.StoreUrls.GetValueOrDefault(p, ""), null, null));
    }

    /// <summary>MobileApp:MinimumVersion reste un plancher commun aux deux plateformes.</summary>
    private static string? Highest(string? a, string? b) => a is null ? b : b is null ? a : VersionRules.Compare(a, b) >= 0 ? a : b;
}
