namespace BeninConnect.Modules.Feed.Domain.Posts;

public sealed class PostLike
{
    private PostLike()
    {
    }

    public PostLike(Guid postId, Guid userId, DateTimeOffset likedAt)
    {
        PostId = postId;
        UserId = userId;
        LikedAt = likedAt;
    }

    public Guid PostId { get; private set; }
    public Guid UserId { get; private set; }
    public DateTimeOffset LikedAt { get; private set; }
}
