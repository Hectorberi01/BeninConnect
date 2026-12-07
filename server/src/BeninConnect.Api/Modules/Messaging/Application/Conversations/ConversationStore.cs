using BeninConnect.Modules.Messaging.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Messaging.Application;

/// <summary>Outils communs aux handlers de ce cas d'usage.</summary>
/// <summary>Conversations du membre connecté (404 si il n'y participe pas) et messages cités.</summary>
public sealed class ConversationStore(IMessagingDb db, ICurrentUser me, BlockCheck blockCheck)
{
    /// <summary>Conversation où le membre peut écrire : il y participe et personne n'est bloqué.</summary>
    public async Task<Conversation> LoadWritableAsync(Guid id, CancellationToken ct)
    {
        var conversation = await LoadMineAsync(id, ct);
        await blockCheck.EnsureNotBlockedAsync(conversation.ParticipantIds(), ct);
        return conversation;
    }

    public Task<Conversation> LoadMineAsync(Guid id, CancellationToken ct) => LoadForAsync(id, me.Id, ct);

    public async Task<Conversation> LoadForAsync(Guid id, Guid userId, CancellationToken ct)
    {
        var conversation = await db.Conversations.Include(c => c.Participants).FirstOrDefaultAsync(c => c.Id == id, ct)
                           ?? throw new NotFoundException("Conversation");
        return conversation.Includes(userId) ? conversation : throw new NotFoundException("Conversation");
    }

    /// <summary>Message cité : de la même conversation (404 sinon).</summary>
    public async Task<Message?> ReplyTargetAsync(Conversation conversation, Guid? replyToId, CancellationToken ct) =>
        replyToId is not { } id
            ? null
            : await db.Messages.AsNoTracking().FirstOrDefaultAsync(m => m.Id == id && m.ConversationId == conversation.Id, ct)
              ?? throw new NotFoundException("Message cité");
}
