using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Jobs.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Jobs.Application.Abstractions;
using BeninConnect.Modules.Jobs.Application.Commands;
using BeninConnect.Modules.Jobs.Application.Dtos;
using BeninConnect.Modules.Jobs.Application.Importer;
using BeninConnect.Modules.Jobs.Domain.Enums;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Jobs.Application.AdminJobs.Handlers;

public sealed class SetJobSourceSecretHandler(IJobsDb db, ISecretProtector protector, IAdminSession admin, TimeProvider clock, JobSourceConfigs sourceConfigs, AdminJobSourceViews sourceViews) : IRequestHandler<SetJobSourceSecretCommand, JobSourceDto>
{
    public async Task<JobSourceDto> Handle(SetJobSourceSecretCommand request, CancellationToken ct)
    {
        var config = await sourceConfigs.ConfigAsync(request.Source, ct);
        var secret = string.IsNullOrWhiteSpace(request.Secret) ? null : request.Secret.Trim();
        config.SetSecret(secret is null ? null : protector.Protect(secret), clock.GetUtcNow());
        await db.SaveChangesAsync(ct);
        await admin.LogAsync(secret is null ? "Secret d'une source d'emploi supprimé" : "Secret d'une source d'emploi enregistré", "JobSource", null,
            JobSources.Label(config.Source), ct);
        return sourceViews.ToDto(config, await sourceViews.ActiveCountsAsync(ct));
    }
}
