using BeninConnect.Modules.Communities.Contracts;
using BeninConnect.Modules.Feed.Domain;
using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Feed.Domain.Posts;
using BeninConnect.Shared.Application.Common;

namespace BeninConnect.Modules.Feed.Application.Posts;

/// <summary>Publications visibles : publiques, celles des communautés dont on est membre, et les siennes ; jamais celles d'un membre bloqué.</summary>
public sealed class PostAccess(IFeedDb db, ICommunityDirectory communityDirectory, IMemberRelations memberRelations, ICurrentUser me)
{
    /// <summary>Auteurs masqués pour le membre connecté (blocage dans un sens ou dans l'autre).</summary>
    public async Task<List<Guid>> BlockedAuthorsAsync(CancellationToken ct) => [.. await memberRelations.GetBlockedRelationsAsync(me.Id, ct)];

    public async Task<IQueryable<Post>> VisibleAsync(IQueryable<Post> posts, CancellationToken ct)
    {
        var memberOf = await communityDirectory.GetCommunityIdsOfMemberAsync(me.Id, ct);
        var blocked = await BlockedAuthorsAsync(ct);
        var id = me.Id;
        return posts.Where(p => !p.IsHidden && !blocked.Contains(p.AuthorId) && (
            p.AuthorId == id
            || p.Visibility == PostVisibility.Public
            || (p.Visibility == PostVisibility.CommunityMembers && p.CommunityId != null && memberOf.Contains(p.CommunityId.Value))));
    }

    public async Task<Post> GetVisibleAsync(Guid id, CancellationToken ct) =>
        await (await VisibleAsync(db.Posts.Include(p => p.Likes), ct)).FirstOrDefaultAsync(p => p.Id == id, ct)
        ?? throw new NotFoundException("Publication");
}
