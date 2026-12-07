using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Modules.Services.Application.Commands;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Services.Application.ProviderSelf.Handlers;

public sealed class SubmitMyProviderHandler(IServicesDb db, TimeProvider clock, MyProviderStore providerStore, MyProviderViews providerViews) : IRequestHandler<SubmitMyProviderCommand, MyProviderDto>
{
    public async Task<MyProviderDto> Handle(SubmitMyProviderCommand request, CancellationToken ct)
    {
        var profile = await providerStore.MineAsync(ct);
        var offerings = await db.Offerings.Where(o => o.ProviderId == profile.Id && o.IsActive).ToListAsync(ct);
        var categories = offerings.Select(o => o.CategoryId).ToList();
        var regulated = await db.Categories.AnyAsync(c => categories.Contains(c.Id) && c.RequiresQualification, ct);
        profile.Submit(offerings.Count, regulated, clock.GetUtcNow());
        await db.SaveChangesAsync(ct);
        return await providerViews.DescribeAsync(profile, ct);
    }
}
