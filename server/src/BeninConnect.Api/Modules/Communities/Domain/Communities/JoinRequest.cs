namespace BeninConnect.Modules.Communities.Domain.Communities;

public sealed class JoinRequest
{
    private JoinRequest()
    {
    }

    public JoinRequest(Guid id, Guid communityId, Guid userId, DateTimeOffset requestedAt)
    {
        Id = id;
        CommunityId = communityId;
        UserId = userId;
        RequestedAt = requestedAt;
    }

    public Guid Id { get; private set; }
    public Guid CommunityId { get; private set; }
    public Guid UserId { get; private set; }
    public DateTimeOffset RequestedAt { get; private set; }
}
