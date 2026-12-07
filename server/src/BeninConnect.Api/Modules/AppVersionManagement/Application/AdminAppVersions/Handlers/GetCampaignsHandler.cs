using BeninConnect.Modules.AppVersionManagement.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.AppVersionManagement.Application;

public sealed class GetCampaignsHandler(IAppVersionsDb db, AppVersionSettings settings) : IRequestHandler<GetCampaignsQuery, PagedResult<CampaignDto>>
{
    public async Task<PagedResult<CampaignDto>> Handle(GetCampaignsQuery q, CancellationToken ct)
    {
        var query = db.Campaigns.AsNoTracking().Where(c => c.AppCode == settings.AppCode && c.Status != CampaignStatus.Superseded);
        var total = await query.CountAsync(ct);
        var page = await query.OrderByDescending(c => c.CreatedAt).Skip(Math.Max(0, q.Skip)).Take(Math.Clamp(q.Take, 1, 100)).ToListAsync(ct);
        return new PagedResult<CampaignDto>(page.Select(AdminAppVersionSupport.ToDto).ToList(), total, q.Skip);
    }
}
