using BeninConnect.Modules.Jobs.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Jobs.Application.AdminJobs;
using BeninConnect.Modules.Jobs.Domain.Enums;
using BeninConnect.Shared.Application.Dtos;

namespace BeninConnect.Modules.Jobs.Application.Dtos;

public sealed record JobSourceDto(
    JobSource Source, string Label, bool IsEnabled, int ImportIntervalMinutes, int MinIntervalMinutes, string? ClientId, bool NeedsClientId,
    bool NeedsSecret, SecretState SecretState, DateTimeOffset? SecretUpdatedAt, IReadOnlyList<JobSearchDefinition> Searches,
    DateTimeOffset? LastRunAt, DateTimeOffset? LastSuccessAt, string? LastError, int LastAdded, int LastUpdated, int LastDuplicates,
    int LastHidden, int LastExpired, int ActiveOffers);

public sealed record JobsAdminOverviewDto(
    bool WorkerEnabled, IReadOnlyList<JobSourceDto> Sources, IReadOnlyList<string> AlertKeywords, int ReportThreshold, IReadOnlyList<LabelCount> Counts);

public sealed record JobReportDto(string Reason, DateTimeOffset CreatedAt, bool Handled);

public sealed record AdminJobOfferDto(
    Guid Id, string Title, string? CompanyName, string LocationLabel, string Country, JobSource Source, string SourceLabel, JobOfferStatus Status,
    HiddenReason HiddenReason, bool NeedsReview, string? AlertKeyword, int ReportCount, bool IsDuplicate, DateTimeOffset PublishedAt,
    DateTimeOffset ImportedAt, string ApplyUrl, string Excerpt, IReadOnlyList<JobReportDto> Reports,
    string ExternalId, string SearchKey, ContractType ContractType, string? ContractLabel, bool IsRemote, string? Department,
    DateTimeOffset LastSeenAt, DateTimeOffset? ClosingAt, DateTimeOffset? ExpiredAt, int Favorites);

/// <summary>Offre complète pour la console (description entière, offre d'origine si doublon).</summary>
public sealed record AdminJobOfferDetailDto(
    AdminJobOfferDto Offer, string Description, string? WorkingTime, string? SalaryLabel, string? SectorLabel, string? CompanyLogoUrl,
    Guid? DuplicateOfId, string? DuplicateOfTitle, string? DuplicateOfSource);
