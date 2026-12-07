using BeninConnect.Modules.AppVersionManagement.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.AppVersionManagement.Application.Abstractions;
using BeninConnect.Modules.AppVersionManagement.Application.Dtos;
using BeninConnect.Modules.AppVersionManagement.Application.Queries;
using BeninConnect.Modules.AppVersionManagement.Domain.UpdateCampaigns;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.AppVersionManagement.Application.AdminAppVersions.Handlers;

public sealed class GetAppVersionsOverviewHandler(IAppVersionsDb db, AppVersionSettings settings, AdminAppVersionSupport support, ReleaseCatalog releaseCatalog) : IRequestHandler<GetAppVersionsOverviewQuery, AppVersionsOverviewDto>
{
    public async Task<AppVersionsOverviewDto> Handle(GetAppVersionsOverviewQuery q, CancellationToken ct)
    {
        var releases = await releaseCatalog.GetAsync(ct);
        var since = support.ActiveSince;
        var active = db.Installations.AsNoTracking().Where(i => i.AppCode == settings.AppCode && i.LastSeenAt >= since);

        var groups = await active.GroupBy(i => new { i.Platform, i.Version })
            .Select(g => new
            {
                g.Key.Platform, g.Key.Version, Installations = g.Count(),
                Members = g.Where(i => i.UserId != null).Select(i => i.UserId).Distinct().Count(), LastSeenAt = g.Max(i => i.LastSeenAt)
            })
            .ToListAsync(ct);
        var versions = groups
            .Select(g => new VersionShareDto(g.Platform, g.Version, AdminAppVersionSupport.Status(releases, g.Platform, g.Version), g.Installations, g.Members, g.LastSeenAt))
            .OrderBy(v => v.Platform).ThenByDescending(v => v.Version, Comparer<string>.Create(VersionRules.Compare)).ToList();

        var members = await active.Where(i => i.UserId != null)
            .Select(i => new { UserId = i.UserId!.Value, i.Platform, i.Version, i.LastSeenAt }).ToListAsync(ct);
        var memberStatus = AppVersionsData.LatestPerUserAndPlatform(members, m => m.UserId, m => m.Platform, m => m.LastSeenAt)
            .GroupBy(m => m.UserId)
            .Select(g => g.Max(m => AdminAppVersionSupport.Status(releases, m.Platform, m.Version)))
            .ToList();

        var pending = await db.Campaigns.AsNoTracking().Where(c => c.Status == CampaignStatus.PendingApproval).OrderByDescending(c => c.CreatedAt).FirstOrDefaultAsync(ct);
        var sending = await db.Campaigns.AsNoTracking().Where(c => c.Status == CampaignStatus.Approved).OrderBy(c => c.DecidedAt).FirstOrDefaultAsync(ct);
        return new AppVersionsOverviewDto(settings.AppCode, settings.ActiveDays,
            releases.Values.Select(AdminAppVersionSupport.ToDto).ToList(),
            AdminAppVersionSupport.Counts(versions.SelectMany(v => Enumerable.Repeat(v.Status, v.Installations))),
            AdminAppVersionSupport.Counts(memberStatus), versions, pending is null ? null : AdminAppVersionSupport.ToDto(pending), sending is null ? null : AdminAppVersionSupport.ToDto(sending));
    }
}
