using BeninConnect.Modules.Editorial.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Editorial.Application.Abstractions;
using BeninConnect.Shared.Application.Dtos;

namespace BeninConnect.Modules.Editorial.Application.Dtos;

public sealed record CandidateDto(
    Guid Id, CandidateStatus Status, bool IsManual, string SourceName, string SourceUrl, string SourceTitle, string SourceExcerpt,
    string? DraftContent, Guid? TargetCommunityId, string? TargetCommunityName, IReadOnlyList<string> Images,
    DateTimeOffset CollectedAt, DateTimeOffset? ScheduledAt, DateTimeOffset? ReviewedAt, string? Reason,
    Guid? PublishedPostId, DateTimeOffset? PublishedAt, int PublishAttempts, string? LastError);

public sealed record SourceDto(
    Guid Id, string Name, string Url, bool IsEnabled, DateTimeOffset CreatedAt, DateTimeOffset? LastFetchedAt, string? LastError, int CollectedCount);

public sealed record EditorialOverviewDto(
    bool AutomationEnabled, bool LlmConfigured, string LlmModel, Guid OfficialAccountId, string OfficialName, int MaxLength,
    IReadOnlyList<LabelCount> Counts, IReadOnlyList<SourceDto> Sources);

public sealed record UploadedImageDto(string Path);
