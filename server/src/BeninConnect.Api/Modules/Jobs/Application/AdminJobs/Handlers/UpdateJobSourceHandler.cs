using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Jobs.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using BeninConnect.Modules.Jobs.Application.Abstractions;
using BeninConnect.Modules.Jobs.Application.Commands;
using BeninConnect.Modules.Jobs.Application.Dtos;
using BeninConnect.Modules.Jobs.Application.Importer;
using BeninConnect.Modules.Jobs.Domain.Enums;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Jobs.Application.AdminJobs.Handlers;

public sealed class UpdateJobSourceHandler(IJobsDb db, JobSourceConfigs sourceConfigs, IAdminSession admin, AdminJobSourceViews sourceViews) : IRequestHandler<UpdateJobSourceCommand, JobSourceDto>
{
    public async Task<JobSourceDto> Handle(UpdateJobSourceCommand request, CancellationToken ct)
    {
        var config = await sourceConfigs.ConfigAsync(request.Source, ct);
        config.Configure(request.IsEnabled, request.ImportIntervalMinutes, request.ClientId, request.Searches ?? []);
        if (config.IsEnabled && JobSourceConfig.NeedsSecret(config.Source) && sourceConfigs.ContextFor(config).Secret is null)
        {
            throw new DomainException("Enregistrez d'abord le secret de cette source.");
        }

        await db.SaveChangesAsync(ct);
        await admin.LogAsync("Source d'offres d'emploi modifiée", "JobSource", null,
            $"{JobSources.Label(config.Source)} — {(config.IsEnabled ? "active" : "désactivée")}, toutes les {config.ImportIntervalMinutes} min, {config.Searches.Count} recherche(s)", ct);
        return sourceViews.ToDto(config, await sourceViews.ActiveCountsAsync(ct));
    }
}
