using BeninConnect.Modules.Feed.Domain;
using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Feed.Application.Commands;
using BeninConnect.Modules.Feed.Application.Dtos;
using BeninConnect.Modules.Feed.Application.Posts;
using BeninConnect.Modules.Feed.Domain.Posts;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Feed.Application.PostDeletion;

public sealed class UpdatePostHandler(IFeedDb db, IMemberDirectory memberDirectory, IMemberRelations memberRelations, ICurrentUser me, TimeProvider clock) : IRequestHandler<UpdatePostCommand, PostDto>
{
    public async Task<PostDto> Handle(UpdatePostCommand request, CancellationToken ct)
    {
        var post = await db.Posts.Include(p => p.Likes).FirstOrDefaultAsync(p => p.Id == request.Id, ct) ?? throw new NotFoundException("Publication");
        if (post.AuthorId != me.Id)
        {
            throw new ForbiddenException("Vous ne pouvez modifier que vos propres publications.");
        }

        var mentions = SocialText.Mentions(request.Mentions, me.Id);
        if (mentions.Count > 0)
        {
            var names = await memberDirectory.GetNamesAsync(mentions, ct);
            var blocked = await memberRelations.GetBlockedRelationsAsync(me.Id, ct);
            mentions = mentions.Where(id => names.ContainsKey(id) && !blocked.Contains(id)).ToList();
        }

        post.Edit(request.Content, string.IsNullOrWhiteSpace(request.ImagePath) ? null : request.ImagePath, request.Visibility, clock.GetUtcNow(),
            string.IsNullOrWhiteSpace(request.VideoPath) ? null : request.VideoPath, request.Images, mentions); // fichiers remplacés, nouveaux mentionnés : événements

        await db.SaveChangesAsync(ct);

        return post.ToDto();
    }
}
