using BeninConnect.Modules.Services.Domain;
using BeninConnect.Modules.Services.Domain.Enums;

namespace BeninConnect.Modules.Services.Application.Dtos;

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
