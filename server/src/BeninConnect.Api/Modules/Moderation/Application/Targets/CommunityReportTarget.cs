using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Communities.Contracts;
using BeninConnect.Modules.Moderation.Domain;
using BeninConnect.Modules.Moderation.Application.Dtos;
using BeninConnect.Modules.Moderation.Domain.Reports;

namespace BeninConnect.Modules.Moderation.Application.Targets;

public sealed class CommunityReportTarget(ICommunityDirectory communityDirectory, ICommunityAdministration communityAdmin, IAdminSession admin) : IDeletableTarget
{
    public ReportTargetType Type => ReportTargetType.Community;

    public async Task<Guid?> OwnerAsync(Guid targetId, CancellationToken ct) =>
        (await communityDirectory.GetInfosAsync([targetId], ct)).GetValueOrDefault(targetId)?.OwnerId;

    public async Task<IReadOnlyDictionary<Guid, TargetPreview>> PreviewsAsync(IReadOnlyCollection<Guid> targetIds, CancellationToken ct) =>
        (await communityDirectory.GetInfosAsync(targetIds, ct)).ToDictionary(c => c.Key, c => new TargetPreview(c.Value.Name, c.Value.OwnerId, null));

    public async Task<string> DeleteAsync(Guid targetId, CancellationToken ct)
    {
        await admin.RequireAsync(Permission.CommunitiesManage, ct);
        await communityAdmin.DeleteAsync(targetId, ct);
        return "Communauté supprimée";
    }
}
