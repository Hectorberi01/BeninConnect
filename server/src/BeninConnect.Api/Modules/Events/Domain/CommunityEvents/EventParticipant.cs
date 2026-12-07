namespace BeninConnect.Modules.Events.Domain.CommunityEvents;

public sealed class EventParticipant
{
    private EventParticipant()
    {
    }

    public EventParticipant(Guid eventId, Guid userId, DateTimeOffset registeredAt)
    {
        EventId = eventId;
        UserId = userId;
        RegisteredAt = registeredAt;
    }

    public Guid EventId { get; private set; }
    public Guid UserId { get; private set; }
    public DateTimeOffset RegisteredAt { get; private set; }
}
