using BeninConnect.Modules.Jobs.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Jobs.Application.Dtos;
using BeninConnect.Modules.Jobs.Domain.Enums;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Jobs.Application.Commands;

public sealed record UpdateJobSourceCommand(JobSource Source, bool IsEnabled, int ImportIntervalMinutes, string? ClientId, IReadOnlyList<JobSearchDefinition>? Searches)
    : ICommand<JobSourceDto>;

/// <summary>Secret vide : supprimé.</summary>
public sealed record SetJobSourceSecretCommand(JobSource Source, string? Secret) : ICommand<JobSourceDto>, IValidatable
{
    public IEnumerable<(string, string)> Validate() =>
        (Secret?.Length ?? 0) > 500 ? [(nameof(Secret), "Secret trop long.")] : [];
}

public sealed record RunJobImportCommand(JobSource Source) : ICommand<ImportReport>;

public sealed record UpdateJobSettingsCommand(IReadOnlyList<string> AlertKeywords, int ReportThreshold) : ICommand<JobsAdminOverviewDto>;

public sealed record ShowJobOfferCommand(Guid Id) : ICommand<AdminJobOfferDto>;

public sealed record HideJobOfferCommand(Guid Id) : ICommand<AdminJobOfferDto>;
