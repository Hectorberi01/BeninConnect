using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Communities.Application;

public sealed class GetMyJoinRequestsHandler(ICommunitiesDb db, ICurrentUser me) : IRequestHandler<GetMyJoinRequestsQuery, IReadOnlyList<Guid>>
{
    public async Task<IReadOnlyList<Guid>> Handle(GetMyJoinRequestsQuery request, CancellationToken ct) =>
        await db.Communities.AsNoTracking()
            .SelectMany(c => c.JoinRequests).Where(r => r.UserId == me.Id).Select(r => r.CommunityId)
            .ToListAsync(ct);
}
