using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Administration.Application.AdminSessions;
using BeninConnect.Modules.Administration.Application.Commands;
using BeninConnect.Modules.Administration.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Administration.Application.AdminBanners.Handlers;

public sealed class ReorderBannersHandler(IAdministrationDb db, IAdminSession admin, BannerSupport support) : IRequestHandler<ReorderBannersCommand, IReadOnlyList<BannerDto>>
{
    public async Task<IReadOnlyList<BannerDto>> Handle(ReorderBannersCommand c, CancellationToken ct)
    {
        await admin.GetAsync(ct);
        var banners = await db.Banners.ToListAsync(ct);
        if (c.Ids.Count != banners.Count || c.Ids.Distinct().Count() != banners.Count || banners.Any(b => !c.Ids.Contains(b.Id)))
        {
            throw new DomainException("L'ordre doit contenir chaque bannière une seule fois.");
        }

        for (var i = 0; i < c.Ids.Count; i++)
        {
            banners.Single(b => b.Id == c.Ids[i]).MoveTo(i);
        }

        await db.SaveChangesAsync(ct);
        await admin.LogAsync("Bannières réordonnées", "Banner", null, $"{banners.Count} bannière(s)", ct);
        return await support.ListAsync(ct);
    }
}
