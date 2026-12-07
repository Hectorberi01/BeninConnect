namespace BeninConnect.Modules.Feed.Domain.Posts;

/// <summary>Publication enregistrée par un membre (onglet « Enregistrés »).</summary>
public sealed class SavedPost
{
    private SavedPost()
    {
    }

    public SavedPost(Guid userId, Guid postId, DateTimeOffset savedAt)
    {
        UserId = userId;
        PostId = postId;
        SavedAt = savedAt;
    }

    public Guid UserId { get; private set; }
    public Guid PostId { get; private set; }
    public DateTimeOffset SavedAt { get; private set; }
}
