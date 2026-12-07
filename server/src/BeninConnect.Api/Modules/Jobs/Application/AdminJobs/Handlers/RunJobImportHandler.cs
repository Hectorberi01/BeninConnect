using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Jobs.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Jobs.Application.Abstractions;
using BeninConnect.Modules.Jobs.Application.Commands;
using BeninConnect.Modules.Jobs.Application.Dtos;
using BeninConnect.Modules.Jobs.Application.Importer;
using BeninConnect.Modules.Jobs.Domain.Enums;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Jobs.Application.AdminJobs.Handlers;

/// <summary>Import lancé depuis la console, même si la source est désactivée (test de la configuration).</summary>
public sealed class RunJobImportHandler(IJobsDb db, JobSourceConfigs sourceConfigs, JobImporter importer, IAdminSession admin) : IRequestHandler<RunJobImportCommand, ImportReport>
{
    public async Task<ImportReport> Handle(RunJobImportCommand request, CancellationToken ct)
    {
        await sourceConfigs.EnsureConfigAsync(ct);
        var config = await db.Sources.AsNoTracking().FirstAsync(s => s.Source == request.Source, ct);
        config.EnsureImportable();

        var report = await importer.RunAsync(request.Source, ct);
        await admin.LogAsync("Import d'offres d'emploi lancé", "JobSource", null,
            $"{JobSources.Label(request.Source)} — {report.Added} ajoutée(s), {report.Updated} mise(s) à jour, {report.Errors.Count} erreur(s)", ct);
        return report;
    }
}
