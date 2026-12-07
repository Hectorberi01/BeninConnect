using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.AppVersionManagement.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.AppVersionManagement.Application.Abstractions;
using BeninConnect.Modules.AppVersionManagement.Application.Commands;
using BeninConnect.Modules.AppVersionManagement.Application.Dtos;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.AppVersionManagement.Application.AdminAppVersions.Handlers;

public sealed class RejectCampaignHandler(IAppVersionsDb db, IAdminSession admin, TimeProvider clock) : IRequestHandler<RejectCampaignCommand, CampaignDto>
{
    public async Task<CampaignDto> Handle(RejectCampaignCommand c, CancellationToken ct)
    {
        var me = await admin.GetAsync(ct);
        var campaign = await db.Campaigns.FirstOrDefaultAsync(x => x.Id == c.Id, ct) ?? throw new NotFoundException("Relance");
        campaign.Reject(c.Reason, me.DisplayName, clock.GetUtcNow());
        await db.SaveChangesAsync(ct);
        await admin.LogAsync("Relance de mise à jour refusée", "UpdateCampaign", campaign.Id, c.Reason ?? "", ct);
        return AdminAppVersionSupport.ToDto(campaign);
    }
}
