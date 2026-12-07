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

public sealed class HidePostHandler(IFeedDb db, AdminPostReader reader, IAdminSession admin, AdminFeedSupport support) : IRequestHandler<HidePostCommand, AdminPostDto>
{
    public async Task<AdminPostDto> Handle(HidePostCommand request, CancellationToken ct)
    {
        var post = await support.LoadAsync(request.Id, ct);
        post.Hide(request.Reason ?? string.Empty);
        await db.SaveChangesAsync(ct);
        await admin.LogAsync("Publication masquée", "Post", post.Id, $"{post.HiddenReason} — « {Text.Excerpt(post.Content)} »", ct);
        return (await reader.DescribeAsync([post], ct))[0];
    }
}
