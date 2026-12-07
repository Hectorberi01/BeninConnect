using BeninConnect.Modules.Feed.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Feed.Application.Commands;
using BeninConnect.Modules.Feed.Application.Dtos;
using BeninConnect.Modules.Feed.Domain.Posts;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Feed.Application.Posts.Handlers;

public sealed class ToggleSaveHandler(IFeedDb db, PostAccess access, ICurrentUser me, TimeProvider clock) : IRequestHandler<ToggleSaveCommand, SaveStateDto>
{
    public async Task<SaveStateDto> Handle(ToggleSaveCommand request, CancellationToken ct)
    {
        var existing = await db.SavedPosts.FirstOrDefaultAsync(s => s.UserId == me.Id && s.PostId == request.PostId, ct);
        if (existing is not null)
        {
            db.SavedPosts.Remove(existing);
            await db.SaveChangesAsync(ct);
            return new SaveStateDto(request.PostId, false);
        }

        await access.GetVisibleAsync(request.PostId, ct);
        db.SavedPosts.Add(new SavedPost(me.Id, request.PostId, clock.GetUtcNow()));
        await db.SaveChangesAsync(ct);
        return new SaveStateDto(request.PostId, true);
    }
}
