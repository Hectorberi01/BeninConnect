using BeninConnect.Modules.Feed.Contracts;
using BeninConnect.Modules.Moderation.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Moderation.Application.Dtos;
using BeninConnect.Modules.Moderation.Domain.Reports;
using BeninConnect.Shared.Application.Common;

namespace BeninConnect.Modules.Moderation.Application.Targets;

public sealed class PostReportTarget(IFeedModeration feedModeration) : IHideableTarget, IDeletableTarget, ISuspendableTarget
{
    public ReportTargetType Type => ReportTargetType.Post;

    public async Task<Guid?> OwnerAsync(Guid targetId, CancellationToken ct) =>
        (await feedModeration.GetPostPreviewsAsync([targetId], ct)).GetValueOrDefault(targetId)?.AuthorId;

    public async Task<IReadOnlyDictionary<Guid, TargetPreview>> PreviewsAsync(IReadOnlyCollection<Guid> targetIds, CancellationToken ct) =>
        (await feedModeration.GetPostPreviewsAsync(targetIds, ct))
        .ToDictionary(p => p.Key, p => new TargetPreview(Text.Excerpt(p.Value.Content, 120), p.Value.AuthorId, p.Value.Id));

    public async Task<string> HideAsync(Guid targetId, string reason, CancellationToken ct)
    {
        await feedModeration.HidePostAsync(targetId, reason, ct);
        return "Publication masquée";
    }

    public async Task<string> DeleteAsync(Guid targetId, CancellationToken ct)
    {
        await feedModeration.DeletePostAsync(targetId, ct);
        return "Publication supprimée";
    }

    public Task<Guid?> MemberToSuspendAsync(Guid targetId, CancellationToken ct) => OwnerAsync(targetId, ct);
}
