using BeninConnect.Shared.Domain;

namespace BeninConnect.Modules.Feed.Domain.Posts;

public sealed class CommentReaction : Reaction
{
    private CommentReaction()
    {
    }

    public CommentReaction(Guid commentId, Guid userId, string emoji, DateTimeOffset now)
    {
        CommentId = commentId;
        UserId = userId;
        Emoji = emoji;
        ReactedAt = now;
    }

    public Guid CommentId { get; private set; }
}
