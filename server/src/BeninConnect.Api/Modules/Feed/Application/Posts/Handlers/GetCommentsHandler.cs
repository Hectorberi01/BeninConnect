using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Feed.Application.Dtos;
using BeninConnect.Modules.Feed.Application.Queries;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Feed.Application.Posts.Handlers;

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
