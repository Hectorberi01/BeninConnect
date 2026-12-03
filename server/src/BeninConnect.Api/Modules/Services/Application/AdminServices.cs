using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Services.Application;

public sealed record ServicesSettingsDto(IReadOnlyList<string> AlertKeywords, int ReportThreshold, int DailyRequestLimit);

public sealed record ServicesOverviewDto(
    int PendingProfiles, int OfferingsToReview, int ReviewsToReview, int OpenReports, int PendingDocuments, int HiddenProfiles, int ActiveProviders,
    int TotalProviders, int RequestsLast7Days, int CompletedLast30Days, int Reviews, double AverageRating, ServicesSettingsDto Settings);

public sealed record CategoryCountDto(Guid Id, string Name, string Icon, string? ParentName, int Providers);

public sealed record CityCountDto(string City, string Country, int Providers);

public sealed record WeekCountDto(DateOnly WeekStart, int Requests, int Accepted, int Completed);

public sealed record ServicesStatsDto(IReadOnlyList<CategoryCountDto> ByCategory, IReadOnlyList<CityCountDto> ByCity, IReadOnlyList<WeekCountDto> RequestsByWeek);

public sealed record AdminProviderDto(
    Guid Id, Guid UserId, string MemberName, string DisplayName, string? PhotoPath, string City, string Country, ProviderStatus Status,
    HiddenReason HiddenReason, string? AlertKeyword, int ReportCount, VerificationLevel VerificationLevel, LegalStatus LegalStatus, int Offerings,
    double RatingAverage, int RatingCount, DateTimeOffset? SubmittedAt, DateTimeOffset? ApprovedAt, DateTimeOffset CreatedAt, int PendingDocuments);

public sealed record AdminReportDto(
    Guid Id, ReportTarget TargetType, Guid TargetId, string TargetLabel, Guid? ProviderId, string AuthorName, string Reason, DateTimeOffset CreatedAt,
    bool Handled, string? Decision);

public sealed record AdminProviderDetailDto(
    AdminProviderDto Provider, string? Bio, string? Phone, bool PhoneIsPublic, ContactPreference ContactPreference, string? Siret, string? Ifu,
    string? PostalCode, double Latitude, double Longitude, int ServiceRadiusKm, bool ServesAtHome, bool HasPremises, bool QualificationDeclared,
    bool HasRegulatedServices, string? ReviewNote, double ResponseRate, int RequestsReceived, int RequestsCompleted, IReadOnlyList<OfferingDto> Offerings,
    IReadOnlyList<DocumentDto> Documents, IReadOnlyList<AdminReportDto> Reports);

public sealed record AdminOfferingDto(
    OfferingDto Offering, Guid ProviderId, string ProviderName, ProviderStatus ProviderStatus, string? ModerationNote, int ReportCount,
    DateTimeOffset CreatedAt, DateTimeOffset UpdatedAt);

public sealed record AdminReviewDto(
    Guid Id, Guid ProviderId, string ProviderName, string AuthorName, int Rating, string? Comment, DateTimeOffset CreatedAt, ReviewStatus Status,
    HiddenReason HiddenReason, string? ModerationNote, int ReportCount, string? ProviderReply);

public sealed record AdminDocumentDto(
    DocumentDto Document, Guid ProviderId, string ProviderName, LegalStatus LegalStatus, string? Siret, string? Ifu, VerificationLevel VerificationLevel);

public sealed record DocumentFile(Stream Content, long? Length, string ContentType, string FileName);

public enum ProviderView
{
    Review,
    Pending,
    Active,
    Hidden,
    Suspended,
    Draft,
    All
}

public enum ModerationView
{
    Review,
    Hidden,
    All
}

public sealed record GetServicesOverviewQuery : IQuery<ServicesOverviewDto>;

public sealed record GetServicesStatsQuery : IQuery<ServicesStatsDto>;

public sealed record GetAdminProvidersQuery(ProviderView View, string? Q, int Skip = 0, int Take = 25) : IQuery<PagedResult<AdminProviderDto>>;

public sealed record GetAdminProviderQuery(Guid Id) : IQuery<AdminProviderDetailDto>;

public sealed record ApproveProviderCommand(Guid Id) : ICommand<AdminProviderDetailDto>;

public sealed record RejectProviderCommand(Guid Id, string Reason) : ICommand<AdminProviderDetailDto>;

public sealed record SuspendProviderCommand(Guid Id, string Reason) : ICommand<AdminProviderDetailDto>;

public sealed record ReinstateProviderCommand(Guid Id) : ICommand<AdminProviderDetailDto>;

public sealed record RevokeVerificationCommand(Guid Id) : ICommand<AdminProviderDetailDto>;

/// <summary>Suppression définitive (SuperAdmin) : profil, offres, demandes, avis, justificatifs et favoris.</summary>
public sealed record DeleteProviderCommand(Guid Id, string Reason) : ICommand<bool>;

public sealed record GetAdminOfferingsQuery(ModerationView View, string? Q, int Skip = 0, int Take = 25) : IQuery<PagedResult<AdminOfferingDto>>;

public sealed record SetOfferingVisibilityCommand(Guid Id, bool Visible, string? Reason) : ICommand<AdminOfferingDto>;

public sealed record GetAdminReviewsQuery(ModerationView View, int Skip = 0, int Take = 25) : IQuery<PagedResult<AdminReviewDto>>;

public sealed record SetReviewVisibilityCommand(Guid Id, bool Visible, string? Reason) : ICommand<AdminReviewDto>;

public sealed record GetAdminServiceReportsQuery(bool Handled, int Skip = 0, int Take = 25) : IQuery<PagedResult<AdminReportDto>>;

public sealed record CloseServiceReportCommand(Guid Id, string? Decision) : ICommand<AdminReportDto>;

public sealed record GetAdminDocumentsQuery(DocumentStatus Status, int Skip = 0, int Take = 25) : IQuery<PagedResult<AdminDocumentDto>>;

public sealed record GetDocumentFileQuery(Guid Id) : IQuery<DocumentFile>;

public sealed record DecideDocumentCommand(Guid Id, bool Approve, string? Reason) : ICommand<AdminDocumentDto>;

public sealed record GetAdminCategoriesQuery : IQuery<IReadOnlyList<CategoryDto>>;

public sealed record SaveCategoryCommand(Guid? Id, string Slug, string Name, string Icon, Guid? ParentId, int SortOrder, bool IsActive,
    bool RequiresQualification) : ICommand<CategoryDto>;

public sealed record UpdateServicesSettingsCommand(IReadOnlyList<string> AlertKeywords, int ReportThreshold, int DailyRequestLimit)
    : ICommand<ServicesSettingsDto>;
