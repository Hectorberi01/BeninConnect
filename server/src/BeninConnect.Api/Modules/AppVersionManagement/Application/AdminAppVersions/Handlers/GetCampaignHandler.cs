using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.AppVersionManagement.Application.Abstractions;
using BeninConnect.Modules.AppVersionManagement.Application.Dtos;
using BeninConnect.Modules.AppVersionManagement.Application.Queries;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.AppVersionManagement.Application.AdminAppVersions.Handlers;

public sealed class GetCampaignHandler(IAppVersionsDb db, IMemberDirectory memberDirectory) : IRequestHandler<GetCampaignQuery, CampaignDetailDto>
{
    public async Task<CampaignDetailDto> Handle(GetCampaignQuery q, CancellationToken ct)
    {
        var campaign = await db.Campaigns.AsNoTracking().FirstOrDefaultAsync(c => c.Id == q.Id, ct) ?? throw new NotFoundException("Relance");
        var recipients = await db.Recipients.AsNoTracking().Where(r => r.CampaignId == q.Id)
            .OrderByDescending(r => r.Required).ThenBy(r => r.Platform).Take(200).ToListAsync(ct);
        var names = await memberDirectory.GetNamesAsync(recipients.Select(r => r.UserId), ct);
        return new CampaignDetailDto(AdminAppVersionSupport.ToDto(campaign), recipients.Select(r => new RecipientDto(
            r.UserId, names.GetValueOrDefault(r.UserId) ?? "Membre supprimé", r.Platform, r.CurrentVersion, r.TargetVersion, r.Required, r.Status, r.NotifiedAt)).ToList());
    }
}
