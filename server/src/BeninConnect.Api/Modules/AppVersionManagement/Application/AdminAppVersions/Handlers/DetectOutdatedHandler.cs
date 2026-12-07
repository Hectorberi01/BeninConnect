using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.AppVersionManagement.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.AppVersionManagement.Application.Commands;
using BeninConnect.Modules.AppVersionManagement.Application.Dtos;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.AppVersionManagement.Application.AdminAppVersions.Handlers;

public sealed class DetectOutdatedHandler(OutdatedDetector detector, IAdminSession admin) : IRequestHandler<DetectOutdatedCommand, CampaignDto?>
{
    public async Task<CampaignDto?> Handle(DetectOutdatedCommand c, CancellationToken ct)
    {
        await admin.GetAsync(ct);
        var (campaign, _) = await detector.RunAsync(ct);
        await admin.LogAsync("Détection des applications non à jour", "UpdateCampaign", campaign?.Id,
            campaign is null ? "Aucun membre à relancer" : $"{campaign.RecipientCount} membre(s) à relancer", ct);
        return campaign is null ? null : AdminAppVersionSupport.ToDto(campaign);
    }
}
