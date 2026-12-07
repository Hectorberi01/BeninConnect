using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Administration.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Administration.Application.AdminSessions;
using BeninConnect.Modules.Administration.Application.Commands;
using BeninConnect.Modules.Administration.Application.Dtos;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Administration.Application.AdminBanners.Handlers;

public sealed class CreateBannerHandler(IAdministrationDb db, IAdminSession admin, TimeProvider clock, BannerSupport support) : IRequestHandler<CreateBannerCommand, BannerDto>
{
    public async Task<BannerDto> Handle(CreateBannerCommand c, CancellationToken ct)
    {
        var me = await admin.GetAsync(ct);
        if (await db.Banners.CountAsync(ct) >= BannerRules.MaxBanners)
        {
            throw new DomainException($"{BannerRules.MaxBanners} bannières au plus : supprimez-en une avant d'en créer une autre.");
        }

        var position = (await db.Banners.MaxAsync(b => (int?)b.Position, ct) ?? -1) + 1;
        var banner = HomeBanner.Create(c.Input.ToContent(), position, me.DisplayName, clock.GetUtcNow());
        db.Banners.Add(banner);
        await db.SaveChangesAsync(ct);
        await admin.LogAsync("Bannière créée", "Banner", banner.Id, banner.Title, ct);
        return support.ToDto(banner);
    }
}
