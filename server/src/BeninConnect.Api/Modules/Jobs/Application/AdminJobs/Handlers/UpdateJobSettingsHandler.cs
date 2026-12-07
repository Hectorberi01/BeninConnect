using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Jobs.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Jobs.Application.Abstractions;
using BeninConnect.Modules.Jobs.Application.Commands;
using BeninConnect.Modules.Jobs.Application.Dtos;
using BeninConnect.Modules.Jobs.Application.Importer;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Jobs.Application.AdminJobs.Handlers;

public sealed class UpdateJobSettingsHandler(IJobsDb db, JobSourceConfigs sourceConfigs, IAdminSession admin, JobsAdminOverview overview) : IRequestHandler<UpdateJobSettingsCommand, JobsAdminOverviewDto>
{
    public async Task<JobsAdminOverviewDto> Handle(UpdateJobSettingsCommand request, CancellationToken ct)
    {
        await sourceConfigs.EnsureConfigAsync(ct);
        var settings = await db.Settings.FirstAsync(ct);
        settings.Update(request.AlertKeywords, request.ReportThreshold);
        await db.SaveChangesAsync(ct);
        await admin.LogAsync("Réglages des offres d'emploi modifiés", "JobSettings", null,
            $"{settings.AlertKeywords.Count} mot(s)-clé(s) d'alerte, masquage à {settings.ReportThreshold} signalement(s)", ct);
        return await overview.ReadAsync(ct);
    }
}
