using BeninConnect.Modules.AppVersionManagement.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.AppVersionManagement.Application.Abstractions;
using BeninConnect.Modules.AppVersionManagement.Application.Dtos;
using BeninConnect.Modules.AppVersionManagement.Domain.UpdateCampaigns;
using BeninConnect.Shared.Application.Common;

namespace BeninConnect.Modules.AppVersionManagement.Application.AdminAppVersions;

/// <summary>Console (permission AppVersionsManage) : versions de référence, parc installé, relances à valider. Chaque décision est journalisée. Outils communs à ses handlers.</summary>
public sealed class AdminAppVersionSupport(AppVersionSettings settings, TimeProvider clock)
{
    public DateTimeOffset ActiveSince => clock.GetUtcNow().AddDays(-settings.ActiveDays);

    public static UpdateStatus Status(IReadOnlyDictionary<string, ReleaseInfo> releases, string platform, string version) =>
        releases.TryGetValue(platform, out var r) ? r.StatusOf(version) : UpdateStatus.Unknown;

    public static StatusCountsDto Counts(IEnumerable<UpdateStatus> statuses)
    {
        var list = statuses.ToList();
        return new StatusCountsDto(list.Count(s => s == UpdateStatus.UpToDate), list.Count(s => s == UpdateStatus.UpdateAvailable),
            list.Count(s => s == UpdateStatus.UpdateRequired), list.Count(s => s == UpdateStatus.Unknown));
    }

    public static ReleaseDto ToDto(ReleaseInfo r) => new(r.Platform, r.LatestVersion, r.MinimumSupportedVersion, r.StoreUrl, r.UpdatedAt, r.UpdatedBy);

    public static CampaignDto ToDto(UpdateCampaign c) => new(c.Id, c.Status, c.CreatedAt, c.RecipientCount, c.RequiredCount, c.SendPush, c.SendEmail,
        c.DecidedBy, c.DecidedAt, c.RejectReason, c.SentAt, c.SentCount, c.SkippedCount, c.FailedCount);
}
