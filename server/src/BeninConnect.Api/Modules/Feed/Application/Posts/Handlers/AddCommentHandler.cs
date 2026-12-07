using BeninConnect.Modules.Feed.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Feed.Application.Commands;
using BeninConnect.Modules.Feed.Application.Dtos;
using BeninConnect.Modules.Feed.Domain.Posts;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Feed.Application.Posts.Handlers;

public sealed class AddCommentHandler(IFeedDb db, PostAccess access, ICurrentUser me, TimeProvider clock, PostMentions postMentions) : IRequestHandler<AddCommentCommand, CommentDto>
{
    public async Task<CommentDto> Handle(AddCommentCommand request, CancellationToken ct)
    {
        var post = await access.GetVisibleAsync(request.PostId, ct);
        Comment? parent = null;
        if (request.ParentId is { } parentId)
        {
            parent = await db.Comments.AsNoTracking().FirstOrDefaultAsync(c => c.Id == parentId && c.PostId == post.Id, ct)
                     ?? throw new NotFoundException("Commentaire");
            if (parent.ParentId is { } root)
            {
                // Réponse à une réponse : rattachée au commentaire d'origine (un seul niveau)
                parent = await db.Comments.AsNoTracking().FirstAsync(c => c.Id == root, ct);
            }
        }

        // CommentAdded : auteur de la publication, auteur du commentaire d'origine et mentionnés prévenus
        var comment = post.AddComment(Guid.NewGuid(), me.Id, request.Content, clock.GetUtcNow(), parent?.Id,
            await postMentions.ValidMentionsAsync(request.Mentions, ct), parent?.AuthorId);
        db.Comments.Add(comment);
        await db.SaveChangesAsync(ct);
        await db.AdjustCountersAsync(post.Id, 1, 0, ct);
        return comment.ToDto();
    }
}
