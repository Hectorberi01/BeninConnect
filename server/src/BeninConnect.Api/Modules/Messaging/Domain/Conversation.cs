using BeninConnect.Shared.Domain;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Messaging.Domain;

/// <summary>Conversation directe entre deux membres ; ses messages sont créés par Post.</summary>
public sealed class Conversation
{
    private readonly List<ConversationParticipant> _participants = [];
    public Guid Id { get; private set; }
    public DateTimeOffset CreatedAt { get; private set; }
    public IReadOnlyCollection<ConversationParticipant> Participants => _participants;
    private Conversation() { }

    public static Conversation CreateDirect(Guid id, Guid userId, Guid otherUserId, DateTimeOffset now)
    {
        if (userId == otherUserId)
        {
            throw new DomainException("Impossible de démarrer une conversation avec soi-même.");
        }

        var conversation = new Conversation { Id = id, CreatedAt = now };
        conversation._participants.Add(new ConversationParticipant(id, userId));
        conversation._participants.Add(new ConversationParticipant(id, otherUserId));
        return conversation;
    }

    public bool Includes(Guid userId) => _participants.Any(p => p.UserId == userId);

    /// <summary>Messages visibles par ce membre : envoyés après sa dernière suppression de la discussion.</summary>
    public DateTimeOffset? ClearedAtFor(Guid userId) => _participants.FirstOrDefault(p => p.UserId == userId)?.ClearedAt;

    /// <summary>Supprime la discussion pour ce membre seulement (l'autre garde son historique).</summary>
    public void ClearFor(Guid userId, DateTimeOffset now)
    {
        var participant = _participants.FirstOrDefault(p => p.UserId == userId)
                          ?? throw new ActionNotAllowedException("Vous ne participez pas à cette conversation.");
        participant.Clear(now);
    }

    /// <summary>replyTo : message cité (même conversation, non supprimé).</summary>
    public Message Post(Guid id, Guid senderId, string content, DateTimeOffset now, bool isSimulated = false, MessageAttachment? attachment = null,
        Guid? sharedPostId = null, Message? replyTo = null)
    {
        if (!Includes(senderId))
        {
            throw new ActionNotAllowedException("Vous ne participez pas à cette conversation.");
        }

        if (replyTo is not null && (replyTo.ConversationId != Id || replyTo.IsDeleted))
        {
            throw new DomainException("Ce message ne peut pas recevoir de réponse.");
        }

        var message = Message.Create(id, Id, senderId, content, now, isSimulated, attachment: attachment, sharedPostId: sharedPostId);
        message.ReplyTo(replyTo?.Id);
        return message;
    }
}
