using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Feed.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Feed.Application.Commands;
using BeninConnect.Modules.Feed.Application.Posts;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Feed.Application.AdminFeed.Handlers;

public sealed class DeletePostHandler(IFeedDb db, IAdminSession admin, AdminFeedSupport support) : IRequestHandler<DeletePostCommand, bool>
{
    public async Task<bool> Handle(DeletePostCommand request, CancellationToken ct)
    {
        var post = await support.LoadAsync(request.Id, ct);
        db.Posts.Remove(post);
        await db.SaveChangesAsync(ct);
        await admin.LogAsync("Publication supprimée", "Post", post.Id, $"« {Text.Excerpt(post.Content)} »", ct);
        return true;
    }
}
