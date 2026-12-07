using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Feed.Application.Dtos;
using BeninConnect.Modules.Feed.Application.Posts;
using BeninConnect.Modules.Feed.Application.Queries;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Feed.Application.AdminFeed.Handlers;

public sealed class GetAdminCommentsHandler(IFeedDb db, IMemberDirectory memberDirectory) : IRequestHandler<GetAdminCommentsQuery, IReadOnlyList<AdminCommentDto>>
{
    public async Task<IReadOnlyList<AdminCommentDto>> Handle(GetAdminCommentsQuery request, CancellationToken ct)
    {
        var comments = await db.Comments.AsNoTracking().Where(c => c.PostId == request.PostId).OrderBy(c => c.CreatedAt).ToListAsync(ct);
        var names = await memberDirectory.GetNamesAsync(comments.Select(c => c.AuthorId), ct);
        return comments.Select(c => new AdminCommentDto(c.Id, c.PostId, c.AuthorId, names.GetValueOrDefault(c.AuthorId) ?? "Membre supprimé", c.Content, c.CreatedAt))
            .ToList();
    }
}
