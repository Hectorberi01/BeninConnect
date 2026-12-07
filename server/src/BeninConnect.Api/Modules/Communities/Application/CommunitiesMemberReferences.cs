using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Communities.Application.Communities;
using BeninConnect.Shared.Application.ScheduledTasks;

namespace BeninConnect.Modules.Communities.Application;

/// <summary>Membres encore présents dans ce module : mêmes colonnes que celles effacées par DeleteMemberCommunities.</summary>
public sealed class CommunitiesMemberReferences(ICommunitiesDb db) : IMemberReferences
{
    public async Task<IReadOnlyCollection<Guid>> MemberIdsAsync(CancellationToken ct) =>
    [
        .. await db.Communities.Select(c => c.OwnerId).Distinct().ToListAsync(ct),
        .. await db.Communities.SelectMany(c => c.Members).Select(m => m.UserId).Distinct().ToListAsync(ct),
        .. await db.Communities.SelectMany(c => c.JoinRequests).Select(r => r.UserId).Distinct().ToListAsync(ct)
    ];
}
