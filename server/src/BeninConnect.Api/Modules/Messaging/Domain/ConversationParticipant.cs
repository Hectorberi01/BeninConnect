namespace BeninConnect.Modules.Messaging.Domain;

/// <summary>Membre d'une conversation et date à laquelle il a supprimé la discussion de son côté.</summary>
public sealed class ConversationParticipant
{
    private ConversationParticipant()
    {
    }

    public ConversationParticipant(Guid conversationId, Guid userId)
    {
        ConversationId = conversationId;
        UserId = userId;
    }

    public Guid ConversationId { get; private set; }
    public Guid UserId { get; private set; }

    /// <summary>Discussion supprimée par ce membre : les messages antérieurs lui sont masqués.</summary>
    public DateTimeOffset? ClearedAt { get; private set; }

    public void Clear(DateTimeOffset now) => ClearedAt = now;
}
