namespace BeninConnect.Modules.AppVersionManagement.Api;

public sealed record ReleaseBody(string? LatestVersion, string? MinimumSupportedVersion, string StoreUrl);

public sealed record ApproveCampaignBody(bool SendPush, bool SendEmail);
