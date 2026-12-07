using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Modules.Services.Application.Queries;
using BeninConnect.Modules.Services.Application.Search;
using BeninConnect.Modules.Services.Domain.Enums;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Services.Application.Admin;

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
