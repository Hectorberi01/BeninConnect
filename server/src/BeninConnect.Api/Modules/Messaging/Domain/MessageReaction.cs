using BeninConnect.Shared.Domain;

namespace BeninConnect.Modules.Messaging.Domain;

/// <summary>Réaction (emoji) d'un membre à un message.</summary>
public sealed class MessageReaction : Reaction
{
    private MessageReaction()
    {
    }

    public MessageReaction(Guid messageId, Guid userId, string emoji, DateTimeOffset now)
    {
        MessageId = messageId;
        UserId = userId;
        Emoji = emoji;
        ReactedAt = now;
    }

    public Guid MessageId { get; private set; }
}
