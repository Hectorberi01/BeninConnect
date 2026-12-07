namespace BeninConnect.Modules.AppVersionManagement.Api.Requests;

public sealed record ReleaseBody(string? LatestVersion, string? MinimumSupportedVersion, string StoreUrl);

public sealed record ApproveCampaignBody(bool SendPush, bool SendEmail);
