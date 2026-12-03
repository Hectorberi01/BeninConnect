using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Services.Application;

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

public sealed class GetServicesStatsHandler(IServicesDb db, TimeProvider clock, ServicesConfiguration servicesConfig, CategoryCounts categoryCounts) : IRequestHandler<GetServicesStatsQuery, ServicesStatsDto>
{
    public async Task<ServicesStatsDto> Handle(GetServicesStatsQuery request, CancellationToken ct)
    {
        await servicesConfig.EnsureCatalogAsync(ct);
        var counts = await categoryCounts.ActiveProvidersByCategoryAsync(ct);
        var categories = await db.Categories.AsNoTracking().ToDictionaryAsync(c => c.Id, ct);
        var byCategory = categories.Values.Where(c => c.ParentId is not null && counts.ContainsKey(c.Id))
            .Select(c => new CategoryCountDto(c.Id, c.Name, c.Icon, categories.GetValueOrDefault(c.ParentId!.Value)?.Name, counts[c.Id]))
            .OrderByDescending(c => c.Providers).ThenBy(c => c.Name).ToList();
        var byCity = (await db.Providers.AsNoTracking().Where(p => p.Status == ProviderStatus.Active && p.HiddenReason == HiddenReason.None)
                .GroupBy(p => new { p.City, p.Country }).Select(g => new { g.Key.City, g.Key.Country, Count = g.Count() }).ToListAsync(ct))
            .OrderByDescending(x => x.Count).Take(20).Select(x => new CityCountDto(x.City, x.Country, x.Count)).ToList();

        // 12 dernières semaines (lundi au dimanche, UTC)
        var today = DateOnly.FromDateTime(clock.GetUtcNow().UtcDateTime);
        var monday = today.AddDays(-(((int)today.DayOfWeek + 6) % 7));
        var first = monday.AddDays(-7 * 11);
        var since = new DateTimeOffset(first.ToDateTime(TimeOnly.MinValue), TimeSpan.Zero);
        var rows = await db.Requests.AsNoTracking().Where(r => r.CreatedAt >= since).Select(r => new { r.CreatedAt, r.Status, r.RespondedAt }).ToListAsync(ct);
        var weeks = Enumerable.Range(0, 12).Select(i => first.AddDays(7 * i)).Select(week =>
        {
            var inWeek = rows.Where(r => DateOnly.FromDateTime(r.CreatedAt.UtcDateTime) >= week && DateOnly.FromDateTime(r.CreatedAt.UtcDateTime) < week.AddDays(7)).ToList();
            return new WeekCountDto(week, inWeek.Count, inWeek.Count(r => r.Status is RequestStatus.Accepted or RequestStatus.Completed),
                inWeek.Count(r => r.Status == RequestStatus.Completed));
        }).ToList();
        return new ServicesStatsDto(byCategory, byCity, weeks);
    }
}
