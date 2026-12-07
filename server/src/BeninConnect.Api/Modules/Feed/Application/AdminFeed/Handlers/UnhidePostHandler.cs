using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Feed.Contracts;
using BeninConnect.Modules.Feed.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Feed.Application.Commands;
using BeninConnect.Modules.Feed.Application.Posts;
using BeninConnect.Modules.Feed.Contracts.Dtos;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Feed.Application.AdminFeed.Handlers;

public sealed class UnhidePostHandler(IFeedDb db, AdminPostReader reader, IAdminSession admin, AdminFeedSupport support) : IRequestHandler<UnhidePostCommand, AdminPostDto>
{
    public async Task<AdminPostDto> Handle(UnhidePostCommand request, CancellationToken ct)
    {
        var post = await support.LoadAsync(request.Id, ct);
        post.Unhide();
        await db.SaveChangesAsync(ct);
        await admin.LogAsync("Publication rétablie", "Post", post.Id, $"« {Text.Excerpt(post.Content)} »", ct);
        return (await reader.DescribeAsync([post], ct))[0];
    }
}
