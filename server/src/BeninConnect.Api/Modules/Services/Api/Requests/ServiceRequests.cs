using Microsoft.AspNetCore.Mvc;
using BeninConnect.Modules.Services.Domain;
using BeninConnect.Modules.Services.Domain.Enums;
using BeninConnect.Modules.Services.Domain.ValueObjects;

namespace BeninConnect.Modules.Services.Api.Requests;

public sealed record ProviderRequest(ProviderDetails Profile, bool QualificationDeclared);

public sealed record ServiceRequestBody(Guid OfferingId, string Message, DateOnly? PreferredDate, string? City);

public sealed record ReviewBody(int Rating, string? Comment);

public sealed record ReplyBody(string Reply);

public sealed record ServiceReportBody(ReportTarget TargetType, Guid TargetId, string Reason);

public sealed record VisibilityBody(string? Reason);

public sealed record DecisionBody(string? Reason);

public sealed record CategoryBody(string Slug, string Name, string Icon, Guid? ParentId, int SortOrder, bool IsActive, bool RequiresQualification);

public sealed record ServicesSettingsBody(IReadOnlyList<string> AlertKeywords, int ReportThreshold, int DailyRequestLimit);
