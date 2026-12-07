using System.Text;
using BeninConnect.Modules.Jobs.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Jobs.Domain.Enums;
using BeninConnect.Shared.Application.Dtos;

namespace BeninConnect.Modules.Jobs.Application.Dtos;

public sealed record JobOfferSummaryDto(
    Guid Id, string Title, string? CompanyName, string? CompanyLogoUrl, string LocationLabel, string Country, string? Department,
    ContractType ContractType, string? ContractLabel, bool IsRemote, DateTimeOffset PublishedAt, JobSource Source, string SourceLabel,
    JobOfferStatus Status, bool IsFavorite);

public sealed record JobOfferDto(
    Guid Id, string Title, string Description, string? CompanyName, string? CompanyLogoUrl, string LocationLabel, string Country,
    string? Department, string? PostalCode, double? Latitude, double? Longitude, ContractType ContractType, string? ContractLabel, bool IsRemote,
    string? WorkingTime, string? SalaryLabel, string? SectorLabel, string ApplyUrl, JobSource Source, string SourceLabel,
    DateTimeOffset PublishedAt, DateTimeOffset? ClosingAt, JobOfferStatus Status, bool IsFavorite, bool ReportedByMe);

public sealed record JobPageDto(IReadOnlyList<JobOfferSummaryDto> Items, string? NextCursor);

public sealed record JobFiltersDto(
    int Total, int Remote, IReadOnlyList<LabelCount> Countries, IReadOnlyList<LabelCount> Departments, IReadOnlyList<LabelCount> Contracts,
    IReadOnlyList<LabelCount> Sources);

public sealed record FavoriteDto(Guid OfferId, bool IsFavorite);
