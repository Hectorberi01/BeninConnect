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

public sealed class ApproveCampaignHandler(IAppVersionsDb db, IAdminSession admin, TimeProvider clock) : IRequestHandler<ApproveCampaignCommand, CampaignDto>
{
    public async Task<CampaignDto> Handle(ApproveCampaignCommand c, CancellationToken ct)
    {
        var me = await admin.GetAsync(ct);
        var campaign = await db.Campaigns.FirstOrDefaultAsync(x => x.Id == c.Id, ct) ?? throw new NotFoundException("Relance");
        campaign.Approve(c.SendPush, c.SendEmail, me.DisplayName, clock.GetUtcNow());
        await db.SaveChangesAsync(ct);
        var channels = string.Join(" + ", new[] { c.SendPush ? "push" : null, c.SendEmail ? "email" : null }.OfType<string>());
        await admin.LogAsync("Relance de mise à jour validée", "UpdateCampaign", campaign.Id, $"{campaign.RecipientCount} membre(s), {channels}", ct);
        return AdminAppVersionSupport.ToDto(campaign);
    }
}
