using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Administration.Application;

public sealed class UpdateBannerHandler(IAdministrationDb db, IAdminSession admin, IEventBus bus, TimeProvider clock, BannerSupport support) : IRequestHandler<UpdateBannerCommand, BannerDto>
{
    public async Task<BannerDto> Handle(UpdateBannerCommand c, CancellationToken ct)
    {
        var me = await admin.GetAsync(ct);
        var banner = await db.Banners.FirstOrDefaultAsync(b => b.Id == c.Id, ct) ?? throw new NotFoundException("Bannière");
        var released = banner.Update(c.Input.ToContent(), me.DisplayName, clock.GetUtcNow());
        if (released is not null)
        {
            await bus.PublishAsync(new ImagesReleased([released]), ct);
        }

        await db.SaveChangesAsync(ct);
        await admin.LogAsync("Bannière modifiée", "Banner", banner.Id, $"{banner.Title}{(banner.IsActive ? "" : " (masquée)")}", ct);
        return support.ToDto(banner);
    }
}
