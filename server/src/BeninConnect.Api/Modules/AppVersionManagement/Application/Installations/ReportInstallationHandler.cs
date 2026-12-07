using BeninConnect.Modules.AppVersionManagement.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.AppVersionManagement.Application.Abstractions;
using BeninConnect.Modules.AppVersionManagement.Application.Commands;
using BeninConnect.Modules.AppVersionManagement.Application.Dtos;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.AppVersionManagement.Application.Installations;

public sealed class ReportInstallationHandler(IAppVersionsDb db, AppVersionSettings settings, ICurrentUser me, TimeProvider clock, ReleaseCatalog releaseCatalog) : IRequestHandler<ReportInstallationCommand, AppVersionStatusDto>
{
    public async Task<AppVersionStatusDto> Handle(ReportInstallationCommand c, CancellationToken ct)
    {
        if (c.InstallationId == Guid.Empty)
        {
            throw new BeninConnect.Shared.Domain.DomainErrors.DomainException("Identifiant d'installation manquant.");
        }

        var appCode = c.AppCode is null ? settings.AppCode : VersionRules.AppCode(c.AppCode);
        var platform = VersionRules.Platform(c.Platform);
        var version = VersionRules.Version(c.Version);
        var build = VersionRules.Build(c.BuildNumber);
        var os = VersionRules.Text(c.OsVersion, VersionRules.MaxOsLength);
        var push = VersionRules.Text(c.PushToken, AppInstallation.MaxPushTokenLength);
        Guid? userId = me.IsAuthenticated ? me.Id : null;
        var now = clock.GetUtcNow();

        for (var attempt = 0; ; attempt++)
        {
            var installation = await db.Installations.FirstOrDefaultAsync(i => i.InstallationId == c.InstallationId && i.AppCode == appCode, ct);
            if (installation is null)
            {
                installation = AppInstallation.Create(c.InstallationId, appCode, platform, now);
                db.Installations.Add(installation);
            }

            installation.Report(userId, platform, version, build, os, push, now);
            try
            {
                await db.SaveChangesAsync(ct);
                break;
            }
            catch (DbUpdateException) when (attempt == 0)
            {
                // Deux premiers appels simultanés : l'autre a créé la ligne, on la met à jour
                db.DiscardChanges();
            }
        }

        var release = (await releaseCatalog.GetAsync(ct))[platform];
        var status = release.StatusOf(version);
        return new AppVersionStatusDto(version, release.LatestVersion, release.MinimumSupportedVersion, AppVersionsData.Code(status),
            status == UpdateStatus.UpdateRequired, release.StoreUrl);
    }
}
