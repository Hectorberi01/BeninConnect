using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Moderation.Domain;

namespace BeninConnect.Modules.Moderation.Application;

public sealed class MemberReportTarget(IMemberDirectory memberDirectory) : ISuspendableTarget
{
    public ReportTargetType Type => ReportTargetType.User;

    public async Task<Guid?> OwnerAsync(Guid targetId, CancellationToken ct) => await memberDirectory.ExistsAsync(targetId, ct) ? targetId : null;

    public async Task<IReadOnlyDictionary<Guid, TargetPreview>> PreviewsAsync(IReadOnlyCollection<Guid> targetIds, CancellationToken ct) =>
        (await memberDirectory.GetNamesAsync(targetIds, ct)).ToDictionary(n => n.Key, n => new TargetPreview(n.Value, n.Key, null));

    public Task<Guid?> MemberToSuspendAsync(Guid targetId, CancellationToken ct) => Task.FromResult<Guid?>(targetId);
}
