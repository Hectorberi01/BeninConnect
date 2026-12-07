using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Modules.Services.Application.Queries;
using BeninConnect.Modules.Services.Domain.Enums;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Services.Application.Admin;

// Console des services : tableau de bord.
public sealed class GetServicesOverviewHandler(IServicesDb db, TimeProvider clock, ServicesConfiguration servicesConfig) : IRequestHandler<GetServicesOverviewQuery, ServicesOverviewDto>
{
    public async Task<ServicesOverviewDto> Handle(GetServicesOverviewQuery request, CancellationToken ct)
    {
        var settings = await servicesConfig.SettingsAsync(ct);
        var now = clock.GetUtcNow();
        var published = db.Reviews.Where(r => r.Status == ReviewStatus.Published);
        return new ServicesOverviewDto(
            await db.Providers.CountAsync(p => p.Status == ProviderStatus.PendingReview, ct),
            await db.Offerings.CountAsync(o => o.HiddenReason == HiddenReason.AlertKeyword || o.HiddenReason == HiddenReason.Reports, ct),
            await db.Reviews.CountAsync(r => r.HiddenReason == HiddenReason.Reports, ct),
            await db.Reports.CountAsync(r => !r.Handled, ct),
            await db.Documents.CountAsync(d => d.Status == DocumentStatus.Pending, ct),
            await db.Providers.CountAsync(p => p.HiddenReason != HiddenReason.None, ct),
            await db.Providers.CountAsync(p => p.Status == ProviderStatus.Active && p.HiddenReason == HiddenReason.None, ct),
            await db.Providers.CountAsync(ct),
            await db.Requests.CountAsync(r => r.CreatedAt > now.AddDays(-7), ct),
            await db.Requests.CountAsync(r => r.CompletedAt > now.AddDays(-30), ct),
            await published.CountAsync(ct),
            Math.Round(await published.AverageAsync(r => (double?)r.Rating, ct) ?? 0, 2),
            new ServicesSettingsDto(settings.AlertKeywords, settings.ReportThreshold, settings.DailyRequestLimit));
    }
}
