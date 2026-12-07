using BeninConnect.Modules.Jobs.Domain;

namespace BeninConnect.Modules.Jobs.Api.Requests;

public sealed record JobSourceRequest(bool IsEnabled, int ImportIntervalMinutes, string? ClientId, IReadOnlyList<JobSearchDefinition>? Searches);

public sealed record SecretRequest(string? Secret);

public sealed record JobSettingsRequest(IReadOnlyList<string> AlertKeywords, int ReportThreshold);
