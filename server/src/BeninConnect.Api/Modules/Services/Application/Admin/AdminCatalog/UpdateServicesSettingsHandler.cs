using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Services.Application;

public sealed class UpdateServicesSettingsHandler(IServicesDb db, IAdminSession admin, ServicesConfiguration servicesConfig) : IRequestHandler<UpdateServicesSettingsCommand, ServicesSettingsDto>
{
    public async Task<ServicesSettingsDto> Handle(UpdateServicesSettingsCommand request, CancellationToken ct)
    {
        await servicesConfig.EnsureCatalogAsync(ct);
        var settings = await db.Settings.FirstAsync(ct);
        settings.Update(request.AlertKeywords ?? [], request.ReportThreshold, request.DailyRequestLimit);
        await db.SaveChangesAsync(ct);
        await admin.LogAsync("Réglages des services modifiés", "ServicesSettings", null,
            $"{settings.AlertKeywords.Count} mot(s)-clé(s), masquage à {settings.ReportThreshold} signalement(s), {settings.DailyRequestLimit} demande(s) par jour", ct);
        return new ServicesSettingsDto(settings.AlertKeywords, settings.ReportThreshold, settings.DailyRequestLimit);
    }
}
