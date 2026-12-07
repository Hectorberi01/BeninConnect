using BeninConnect.Modules.Administration.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Administration.Application.AdminSessions;
using BeninConnect.Modules.Administration.Application.Dtos;
using BeninConnect.Shared.Application.Common;

namespace BeninConnect.Modules.Administration.Application.AdminBanners;

/// <summary>Outils partagés par les handlers des bannières (console).</summary>
public sealed class BannerSupport(IAdministrationDb db, TimeProvider clock)
{
    public async Task<IReadOnlyList<BannerDto>> ListAsync(CancellationToken ct) =>
        (await db.Banners.AsNoTracking().OrderBy(b => b.Position).ToListAsync(ct)).Select(ToDto).ToList();

    public BannerDto ToDto(HomeBanner b)
    {
        var now = clock.GetUtcNow();
        var status = !b.IsActive ? BannerStatus.Hidden
            : b.EndsAt is { } end && end <= now ? BannerStatus.Ended
            : b.StartsAt is { } start && start > now ? BannerStatus.Scheduled
            : BannerStatus.Live;
        return new BannerDto(b.Id, b.Title, b.ImagePath, b.Target, b.Actions, b.IsActive, b.Position, b.StartsAt, b.EndsAt, status, b.UpdatedAt, b.UpdatedBy);
    }
}
