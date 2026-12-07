using BeninConnect.Modules.AppVersionManagement.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.AppVersionManagement.Domain.UpdateCampaigns;

namespace BeninConnect.Modules.AppVersionManagement.Application.Abstractions;

public interface IAppVersionsDb : IModuleDb
{
    DbSet<AppInstallation> Installations { get; }
    DbSet<AppRelease> Releases { get; }
    DbSet<UpdateCampaign> Campaigns { get; }
    /// <summary>Lecture seule : un destinataire se modifie par sa campagne (UpdateCampaign).</summary>
    IQueryable<CampaignRecipient> Recipients { get; }
}
