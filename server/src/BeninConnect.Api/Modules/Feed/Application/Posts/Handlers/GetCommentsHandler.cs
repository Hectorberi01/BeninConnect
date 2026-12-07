using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Feed.Application;

public sealed class GetCommentsHandler(IFeedDb db, PostAccess access) : IRequestHandler<GetCommentsQuery, IReadOnlyList<CommentDto>>
{
    public async Task<IReadOnlyList<CommentDto>> Handle(GetCommentsQuery request, CancellationToken ct)
    {
        await access.GetVisibleAsync(request.PostId, ct);
        var blocked = await access.BlockedAuthorsAsync(ct);
        return (await db.Comments.AsNoTracking().Include(c => c.Reactions)
                .Where(c => c.PostId == request.PostId && !blocked.Contains(c.AuthorId)).OrderBy(c => c.CreatedAt).ToListAsync(ct))
            .Select(c => c.ToDto()).ToList();
    }
}
