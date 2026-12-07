using BeninConnect.Modules.AppVersionManagement.Domain;
using BeninConnect.Modules.AppVersionManagement.Domain.UpdateCampaigns;

namespace BeninConnect.Modules.AppVersionManagement.Application.Dtos;

public sealed record ReleaseDto(string Platform, string? LatestVersion, string? MinimumSupportedVersion, string StoreUrl, DateTimeOffset? UpdatedAt, string? UpdatedBy);

public sealed record StatusCountsDto(int UpToDate, int UpdateAvailable, int UpdateRequired, int Unknown)
{
    public int Total => UpToDate + UpdateAvailable + UpdateRequired + Unknown;
}

public sealed record VersionShareDto(string Platform, string Version, UpdateStatus Status, int Installations, int Members, DateTimeOffset LastSeenAt);

public sealed record CampaignDto(
    Guid Id, CampaignStatus Status, DateTimeOffset CreatedAt, int RecipientCount, int RequiredCount, bool SendPush, bool SendEmail,
    string? DecidedBy, DateTimeOffset? DecidedAt, string? RejectReason, DateTimeOffset? SentAt, int SentCount, int SkippedCount, int FailedCount);

public sealed record RecipientDto(
    Guid UserId, string Name, string Platform, string CurrentVersion, string TargetVersion, bool Required, RecipientStatus Status, DateTimeOffset? NotifiedAt);

public sealed record CampaignDetailDto(CampaignDto Campaign, IReadOnlyList<RecipientDto> Recipients);

/// <summary>Installations : vues depuis ActiveDays. Members : membres connectés, selon leur installation la plus en retard.</summary>
public sealed record AppVersionsOverviewDto(
    string AppCode, int ActiveDays, IReadOnlyList<ReleaseDto> Releases, StatusCountsDto Installations, StatusCountsDto Members,
    IReadOnlyList<VersionShareDto> Versions, CampaignDto? Pending, CampaignDto? Sending);

public sealed record AdminInstallationDto(
    Guid Id, Guid InstallationId, Guid? UserId, string? MemberName, string Platform, string Version, string BuildNumber, string? OsVersion,
    UpdateStatus Status, DateTimeOffset FirstSeenAt, DateTimeOffset LastSeenAt);
