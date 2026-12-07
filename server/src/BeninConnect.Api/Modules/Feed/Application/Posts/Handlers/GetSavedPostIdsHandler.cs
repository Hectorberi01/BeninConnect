using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Feed.Application;

public sealed class GetSavedPostIdsHandler(IFeedDb db, ICurrentUser me) : IRequestHandler<GetSavedPostIdsQuery, IReadOnlyList<Guid>>
{
    public async Task<IReadOnlyList<Guid>> Handle(GetSavedPostIdsQuery request, CancellationToken ct) =>
        await db.SavedPosts.AsNoTracking().Where(s => s.UserId == me.Id).Select(s => s.PostId).ToListAsync(ct);
}
