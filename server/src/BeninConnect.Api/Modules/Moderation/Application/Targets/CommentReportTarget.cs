using BeninConnect.Modules.Feed.Contracts;
using BeninConnect.Modules.Moderation.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Moderation.Application.Dtos;
using BeninConnect.Modules.Moderation.Domain.Reports;
using BeninConnect.Shared.Application.Common;

namespace BeninConnect.Modules.Moderation.Application.Targets;

public sealed class CommentReportTarget(IFeedModeration feedModeration) : IDeletableTarget, ISuspendableTarget
{
    public ReportTargetType Type => ReportTargetType.Comment;

    public async Task<Guid?> OwnerAsync(Guid targetId, CancellationToken ct) =>
        (await feedModeration.GetCommentPreviewsAsync([targetId], ct)).GetValueOrDefault(targetId)?.AuthorId;

    public async Task<IReadOnlyDictionary<Guid, TargetPreview>> PreviewsAsync(IReadOnlyCollection<Guid> targetIds, CancellationToken ct) =>
        (await feedModeration.GetCommentPreviewsAsync(targetIds, ct))
        .ToDictionary(c => c.Key, c => new TargetPreview(Text.Excerpt(c.Value.Content, 120), c.Value.AuthorId, c.Value.PostId));

    public async Task<string> DeleteAsync(Guid targetId, CancellationToken ct)
    {
        await feedModeration.DeleteCommentAsync(targetId, ct);
        return "Commentaire supprimé";
    }

    public Task<Guid?> MemberToSuspendAsync(Guid targetId, CancellationToken ct) => OwnerAsync(targetId, ct);
}
