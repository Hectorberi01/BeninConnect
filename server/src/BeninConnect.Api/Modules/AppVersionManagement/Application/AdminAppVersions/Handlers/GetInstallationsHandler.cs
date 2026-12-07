using BeninConnect.Modules.AppVersionManagement.Domain;
using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.AppVersionManagement.Application.Abstractions;
using BeninConnect.Modules.AppVersionManagement.Application.Dtos;
using BeninConnect.Modules.AppVersionManagement.Application.Queries;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.AppVersionManagement.Application.AdminAppVersions.Handlers;

public sealed class GetInstallationsHandler(IAppVersionsDb db, AppVersionSettings settings, IMemberDirectory memberDirectory, AdminAppVersionSupport support, ReleaseCatalog releaseCatalog) : IRequestHandler<GetInstallationsQuery, PagedResult<AdminInstallationDto>>
{
    public async Task<PagedResult<AdminInstallationDto>> Handle(GetInstallationsQuery q, CancellationToken ct)
    {
        var releases = await releaseCatalog.GetAsync(ct);
        var since = support.ActiveSince;
        var query = db.Installations.AsNoTracking().Where(i => i.AppCode == settings.AppCode && i.LastSeenAt >= since);
        if (q.Platform is { Length: > 0 })
        {
            var platform = VersionRules.Platform(q.Platform);
            query = query.Where(i => i.Platform == platform);
        }

        if (q.UserId is { } userId)
        {
            query = query.Where(i => i.UserId == userId);
        }

        if (q.Status is { } status)
        {
            // Le statut dépend des versions de référence : filtre sur les couples plateforme / version concernés
            var keys = (await query.Select(i => new { i.Platform, i.Version }).Distinct().ToListAsync(ct))
                .Where(k => AdminAppVersionSupport.Status(releases, k.Platform, k.Version) == status).Select(k => k.Platform + "|" + k.Version).ToList();
            query = query.Where(i => keys.Contains(i.Platform + "|" + i.Version));
        }

        var total = await query.CountAsync(ct);
        var page = await query.OrderByDescending(i => i.LastSeenAt).Skip(Math.Max(0, q.Skip)).Take(Math.Clamp(q.Take, 1, 100)).ToListAsync(ct);
        var names = await memberDirectory.GetNamesAsync(page.Where(i => i.UserId != null).Select(i => i.UserId!.Value).Distinct(), ct);
        return new PagedResult<AdminInstallationDto>(page.Select(i => new AdminInstallationDto(
            i.Id, i.InstallationId, i.UserId, i.UserId is { } u ? names.GetValueOrDefault(u) : null, i.Platform, i.Version, i.BuildNumber, i.OsVersion,
            AdminAppVersionSupport.Status(releases, i.Platform, i.Version), i.FirstSeenAt, i.LastSeenAt)).ToList(), total, q.Skip);
    }
}
