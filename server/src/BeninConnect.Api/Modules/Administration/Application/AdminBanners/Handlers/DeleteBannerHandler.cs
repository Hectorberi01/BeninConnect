using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Administration.Application;

public sealed class DeleteBannerHandler(IAdministrationDb db, IAdminSession admin, IEventBus bus) : IRequestHandler<DeleteBannerCommand, bool>
{
    public async Task<bool> Handle(DeleteBannerCommand c, CancellationToken ct)
    {
        await admin.GetAsync(ct);
        var banner = await db.Banners.FirstOrDefaultAsync(b => b.Id == c.Id, ct) ?? throw new NotFoundException("Bannière");
        db.Banners.Remove(banner);
        await bus.PublishAsync(new ImagesReleased([banner.ImagePath]), ct);
        await db.SaveChangesAsync(ct);
        await admin.LogAsync("Bannière supprimée", "Banner", banner.Id, banner.Title, ct);

        return true;
    }
}
