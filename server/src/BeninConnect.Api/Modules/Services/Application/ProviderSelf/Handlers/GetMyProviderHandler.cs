using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Services.Application;

public sealed class GetMyProviderHandler(IServicesDb db, ICurrentUser me, MyProviderViews providerViews) : IRequestHandler<GetMyProviderQuery, MeDto>
{
    public async Task<MeDto> Handle(GetMyProviderQuery request, CancellationToken ct)
    {
        var profile = await db.Providers
            .AsNoTracking()
            .FirstOrDefaultAsync(p => p.UserId == me.Id, ct);
        return profile is null ? new MeDto(false, null) : new MeDto(true, await providerViews.DescribeAsync(profile, ct));
    }
}
