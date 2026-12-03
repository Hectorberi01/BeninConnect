using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Communities.Contracts;
using BeninConnect.Modules.Feed.Contracts;
using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Moderation.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;

namespace BeninConnect.Modules.Moderation.Application;

/// <summary>Aperçu d'une cible pour la console : texte, auteur ou propriétaire, publication liée.</summary>
public sealed record TargetPreview(string Text, Guid? AuthorId, Guid? PostId);

/// <summary>Ce qu'un type de cible sait faire face à un signalement. Un nouveau type = une nouvelle classe, sans toucher aux handlers.</summary>
public interface IReportTarget
{
    ReportTargetType Type { get; }

    /// <summary>Auteur ou propriétaire (null : cible introuvable).</summary>
    Task<Guid?> OwnerAsync(Guid targetId, CancellationToken ct);

    /// <summary>Aperçus chargés en une requête ; une cible absente du résultat est supprimée.</summary>
    Task<IReadOnlyDictionary<Guid, TargetPreview>> PreviewsAsync(IReadOnlyCollection<Guid> targetIds, CancellationToken ct);

    Task<string> HideAsync(Guid targetId, string reason, CancellationToken ct);

    Task<string> DeleteAsync(Guid targetId, CancellationToken ct);

    /// <summary>Membre à suspendre (null : introuvable).</summary>
    Task<Guid?> MemberToSuspendAsync(Guid targetId, CancellationToken ct);
}

/// <summary>Stratégies de cible, choisies par type.</summary>
public sealed class ReportTargets(IEnumerable<IReportTarget> targets)
{
    private readonly Dictionary<ReportTargetType, IReportTarget> byType = targets.ToDictionary(t => t.Type);

    public IReportTarget For(ReportTargetType type) =>
        byType.TryGetValue(type, out var target) ? target : throw new InvalidOperationException($"Aucune stratégie pour la cible {type}.");
}

public sealed class PostReportTarget(IFeedModeration feedModeration) : IReportTarget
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

public sealed class CommentReportTarget(IFeedModeration feedModeration) : IReportTarget
{
    public ReportTargetType Type => ReportTargetType.Comment;

    public async Task<Guid?> OwnerAsync(Guid targetId, CancellationToken ct) =>
        (await feedModeration.GetCommentPreviewsAsync([targetId], ct)).GetValueOrDefault(targetId)?.AuthorId;

    public async Task<IReadOnlyDictionary<Guid, TargetPreview>> PreviewsAsync(IReadOnlyCollection<Guid> targetIds, CancellationToken ct) =>
        (await feedModeration.GetCommentPreviewsAsync(targetIds, ct))
        .ToDictionary(c => c.Key, c => new TargetPreview(Text.Excerpt(c.Value.Content, 120), c.Value.AuthorId, c.Value.PostId));

    public Task<string> HideAsync(Guid targetId, string reason, CancellationToken ct) => throw ReportTargetRules.OnlyPostsCanBeHidden();

    public async Task<string> DeleteAsync(Guid targetId, CancellationToken ct)
    {
        await feedModeration.DeleteCommentAsync(targetId, ct);
        return "Commentaire supprimé";
    }

    public Task<Guid?> MemberToSuspendAsync(Guid targetId, CancellationToken ct) => OwnerAsync(targetId, ct);
}

public sealed class MemberReportTarget(IMemberDirectory memberDirectory) : IReportTarget
{
    public ReportTargetType Type => ReportTargetType.User;

    public async Task<Guid?> OwnerAsync(Guid targetId, CancellationToken ct) => await memberDirectory.ExistsAsync(targetId, ct) ? targetId : null;

    public async Task<IReadOnlyDictionary<Guid, TargetPreview>> PreviewsAsync(IReadOnlyCollection<Guid> targetIds, CancellationToken ct) =>
        (await memberDirectory.GetNamesAsync(targetIds, ct)).ToDictionary(n => n.Key, n => new TargetPreview(n.Value, n.Key, null));

    public Task<string> HideAsync(Guid targetId, string reason, CancellationToken ct) => throw ReportTargetRules.OnlyPostsCanBeHidden();

    public Task<string> DeleteAsync(Guid targetId, CancellationToken ct) => throw new DomainException("Un membre se suspend, il ne se supprime pas.");

    public Task<Guid?> MemberToSuspendAsync(Guid targetId, CancellationToken ct) => Task.FromResult<Guid?>(targetId);
}

public sealed class CommunityReportTarget(ICommunityDirectory communityDirectory, ICommunityAdministration communityAdmin, IAdminSession admin) : IReportTarget
{
    public ReportTargetType Type => ReportTargetType.Community;

    public async Task<Guid?> OwnerAsync(Guid targetId, CancellationToken ct) =>
        (await communityDirectory.GetInfosAsync([targetId], ct)).GetValueOrDefault(targetId)?.OwnerId;

    public async Task<IReadOnlyDictionary<Guid, TargetPreview>> PreviewsAsync(IReadOnlyCollection<Guid> targetIds, CancellationToken ct) =>
        (await communityDirectory.GetInfosAsync(targetIds, ct)).ToDictionary(c => c.Key, c => new TargetPreview(c.Value.Name, c.Value.OwnerId, null));

    public Task<string> HideAsync(Guid targetId, string reason, CancellationToken ct) => throw ReportTargetRules.OnlyPostsCanBeHidden();

    public async Task<string> DeleteAsync(Guid targetId, CancellationToken ct)
    {
        await admin.RequireAsync(Permission.CommunitiesManage, ct);
        await communityAdmin.DeleteAsync(targetId, ct);
        return "Communauté supprimée";
    }

    public Task<Guid?> MemberToSuspendAsync(Guid targetId, CancellationToken ct) => throw new DomainException("Une communauté ne peut pas être suspendue.");
}

internal static class ReportTargetRules
{
    public static DomainException OnlyPostsCanBeHidden() => new("Seule une publication peut être masquée.");
}
