using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.AppVersionManagement.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.AppVersionManagement.Application.Abstractions;
using BeninConnect.Modules.AppVersionManagement.Application.Commands;
using BeninConnect.Modules.AppVersionManagement.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.AppVersionManagement.Application.AdminAppVersions.Handlers;

public sealed class UpdateReleaseHandler(IAppVersionsDb db, AppVersionSettings settings, IAdminSession admin, TimeProvider clock) : IRequestHandler<UpdateReleaseCommand, ReleaseDto>
{
    public async Task<ReleaseDto> Handle(UpdateReleaseCommand c, CancellationToken ct)
    {
        var platform = VersionRules.Platform(c.Platform);
        var latest = VersionRules.OptionalVersion(c.LatestVersion, "Dernière version");
        var minimum = VersionRules.OptionalVersion(c.MinimumSupportedVersion, "Version minimale");
        var me = await admin.GetAsync(ct);
        var now = clock.GetUtcNow();
        var release = await db.Releases.FirstOrDefaultAsync(r => r.AppCode == settings.AppCode && r.Platform == platform, ct);
        if (release is null)
        {
            release = AppRelease.Create(settings.AppCode, platform, c.StoreUrl, now);
            db.Releases.Add(release);
        }

        release.Update(latest, minimum, c.StoreUrl, me.DisplayName, now);
        await db.SaveChangesAsync(ct);
        await admin.LogAsync("Versions de l'application modifiées", "AppRelease", release.Id,
            $"{platform} : dernière {latest ?? "—"}, minimum {minimum ?? "—"}", ct);
        return new ReleaseDto(platform, release.LatestVersion, release.MinimumSupportedVersion, release.StoreUrl, release.UpdatedAt, release.UpdatedBy);
    }
}
