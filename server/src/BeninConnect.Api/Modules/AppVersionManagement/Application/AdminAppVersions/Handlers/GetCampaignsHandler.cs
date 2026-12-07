using BeninConnect.Modules.AppVersionManagement.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.AppVersionManagement.Application.Abstractions;
using BeninConnect.Modules.AppVersionManagement.Application.Dtos;
using BeninConnect.Modules.AppVersionManagement.Application.Queries;
using BeninConnect.Modules.AppVersionManagement.Domain.UpdateCampaigns;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.AppVersionManagement.Application.AdminAppVersions.Handlers;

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
