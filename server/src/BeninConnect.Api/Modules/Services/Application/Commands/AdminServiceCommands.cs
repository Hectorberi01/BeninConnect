using BeninConnect.Shared.Application;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Services.Application.Commands;

public sealed record ApproveProviderCommand(Guid Id) : ICommand<AdminProviderDetailDto>;

public sealed record RejectProviderCommand(Guid Id, string Reason) : ICommand<AdminProviderDetailDto>;

public sealed record SuspendProviderCommand(Guid Id, string Reason) : ICommand<AdminProviderDetailDto>;

public sealed record ReinstateProviderCommand(Guid Id) : ICommand<AdminProviderDetailDto>;

public sealed record RevokeVerificationCommand(Guid Id) : ICommand<AdminProviderDetailDto>;

/// <summary>Suppression définitive (SuperAdmin) : profil, offres, demandes, avis, justificatifs et favoris.</summary>
public sealed record DeleteProviderCommand(Guid Id, string Reason) : ICommand<bool>;

public sealed record SetOfferingVisibilityCommand(Guid Id, bool Visible, string? Reason) : ICommand<AdminOfferingDto>;

public sealed record SetReviewVisibilityCommand(Guid Id, bool Visible, string? Reason) : ICommand<AdminReviewDto>;

public sealed record CloseServiceReportCommand(Guid Id, string? Decision) : ICommand<AdminReportDto>;

public sealed record DecideDocumentCommand(Guid Id, bool Approve, string? Reason) : ICommand<AdminDocumentDto>;

public sealed record SaveCategoryCommand(Guid? Id, string Slug, string Name, string Icon, Guid? ParentId, int SortOrder, bool IsActive,
    bool RequiresQualification) : ICommand<CategoryDto>;

public sealed record UpdateServicesSettingsCommand(IReadOnlyList<string> AlertKeywords, int ReportThreshold, int DailyRequestLimit)
    : ICommand<ServicesSettingsDto>;
