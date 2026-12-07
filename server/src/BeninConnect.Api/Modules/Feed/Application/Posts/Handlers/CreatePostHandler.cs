using BeninConnect.Modules.Communities.Contracts;
using BeninConnect.Modules.Feed.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Feed.Application.Commands;
using BeninConnect.Modules.Feed.Application.Dtos;
using BeninConnect.Modules.Feed.Domain.Posts;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Feed.Application.Posts.Handlers;

public sealed class CreatePostHandler(IFeedDb db, ICommunityDirectory communityDirectory, ICurrentUser me, TimeProvider clock, PostMentions postMentions) : IRequestHandler<CreatePostCommand, PostDto>
{
    public async Task<PostDto> Handle(CreatePostCommand request, CancellationToken ct)
    {
        if (request.CommunityId is { } communityId)
        {
            if (!await communityDirectory.IsMemberAsync(communityId, me.Id, ct))
            {
                throw new ForbiddenException("Rejoignez la communauté pour y publier.");
            }
        }

        var post = Post.Create(Guid.NewGuid(), me.Id, request.CommunityId, request.Content, request.ImagePath, request.Visibility, clock.GetUtcNow(),
            string.IsNullOrWhiteSpace(request.VideoPath) ? null : request.VideoPath, request.Images, await postMentions.ValidMentionsAsync(request.Mentions, ct));
        db.Posts.Add(post); // MembersMentionedInPost : les mentionnés sont prévenus
        await db.SaveChangesAsync(ct);
        return post.ToDto();
    }
}
