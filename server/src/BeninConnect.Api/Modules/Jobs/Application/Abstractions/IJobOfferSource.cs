using BeninConnect.Modules.Jobs.Domain;
using BeninConnect.Modules.Jobs.Application.Dtos;
using BeninConnect.Modules.Jobs.Domain.Enums;

namespace BeninConnect.Modules.Jobs.Application.Abstractions;

/// <summary>Adaptateur d'une API d'offres d'emploi.</summary>
public interface IJobOfferSource
{
    JobSource Source { get; }

    IAsyncEnumerable<ImportedOfferData> FetchRecentAsync(JobSourceContext context, JobSearchDefinition search, int sinceDays, CancellationToken ct);

    /// <summary>Faux : offre retirée chez la source. Null : la source ne permet pas de le savoir.</summary>
    Task<bool?> StillExistsAsync(JobSourceContext context, string externalId, CancellationToken ct);
}
