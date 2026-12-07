using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Feed.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Feed.Application.Commands;
using BeninConnect.Modules.Feed.Application.Posts;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Feed.Application.AdminFeed.Handlers;

public sealed class DeleteCommentHandler(IFeedDb db, IAdminSession admin) : IRequestHandler<DeleteCommentCommand, bool>
{
    public async Task<bool> Handle(DeleteCommentCommand request, CancellationToken ct)
    {
        var comment = await db.Comments.FirstOrDefaultAsync(c => c.Id == request.Id, ct) ?? throw new NotFoundException("Commentaire");
        db.Comments.Remove(comment);
        await db.SaveChangesAsync(ct);
        await db.AdjustCountersAsync(comment.PostId, -1, 0, ct);
        await admin.LogAsync("Commentaire supprimé", "Comment", comment.Id, $"« {Text.Excerpt(comment.Content)} »", ct);
        return true;
    }
}
