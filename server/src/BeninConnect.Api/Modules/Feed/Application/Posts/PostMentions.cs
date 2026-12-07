using BeninConnect.Modules.Feed.Domain;
using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Feed.Domain.Posts;
using BeninConnect.Shared.Application.Common;

namespace BeninConnect.Modules.Feed.Application.Posts;

/// <summary>Mentions d'une publication ou d'un commentaire : membres valides (l'annonce part des événements de domaine).</summary>
public sealed class PostMentions(IMemberDirectory memberDirectory, IMemberRelations memberRelations, ICurrentUser me)
{
    /// <summary>Membres existants, ni soi-même ni bloqués (dans un sens ou dans l'autre).</summary>
    public async Task<List<Guid>> ValidMentionsAsync(IReadOnlyList<Guid>? ids, CancellationToken ct)
    {
        var wanted = SocialText.Mentions(ids, me.Id);
        if (wanted.Count == 0)
        {
            return wanted;
        }

        var existing = await memberDirectory.GetNamesAsync(wanted, ct);
        var blocked = await memberRelations.GetBlockedRelationsAsync(me.Id, ct);
        return wanted.Where(id => existing.ContainsKey(id) && !blocked.Contains(id)).ToList();
    }
}
