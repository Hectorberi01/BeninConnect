using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Administration.Application.AdminSessions;
using BeninConnect.Modules.Administration.Application.Dtos;
using BeninConnect.Modules.Administration.Application.Queries;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Administration.Application.AdminBanners.Handlers;

public sealed class GetAppBannersHandler(IAdministrationDb db, TimeProvider clock) : IRequestHandler<GetAppBannersQuery, IReadOnlyList<AppBannerDto>>
{
    public async Task<IReadOnlyList<AppBannerDto>> Handle(GetAppBannersQuery q, CancellationToken ct)
    {
        var now = clock.GetUtcNow();
        var banners = await db.Banners.AsNoTracking()
            .Where(b => b.IsActive && (b.StartsAt == null || b.StartsAt <= now) && (b.EndsAt == null || b.EndsAt > now))
            .OrderBy(b => b.Position).Take(10).ToListAsync(ct);
        return banners.Select(b => new AppBannerDto(b.Id, b.Title, b.ImagePath, b.Target, b.Actions)).ToList();
    }
}
