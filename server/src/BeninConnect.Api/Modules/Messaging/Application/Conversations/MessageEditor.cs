using BeninConnect.Modules.Messaging.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Messaging.Application.Dtos;
using BeninConnect.Shared.Application.IntegrationEvents;

namespace BeninConnect.Modules.Messaging.Application.Conversations;

/// <summary>Modification d'un message existant (réaction, édition, suppression) puis diffusion aux participants connectés.</summary>
public sealed class MessageEditor(IMessagingDb db, IEventBus bus, ConversationStore conversationStore, IChatNotifier live, MessageViews messageViews)
{
    /// <summary>Modifie un message de la conversation puis prévient les participants connectés.</summary>
    /// <param name="eventOf">Événement qui accompagne la modification (ex. pièce jointe libérée), publié avec elle.</param>
    public async Task<MessageDto> ChangeAsync(Guid conversationId, Guid messageId, Action<Message> change, CancellationToken ct,
        Func<IIntegrationEvent?>? eventOf = null)
    {
        var conversation = await conversationStore.LoadMineAsync(conversationId, ct);
        var message = await db.Messages.Include(m => m.Reactions)
                          .FirstOrDefaultAsync(m => m.Id == messageId && m.ConversationId == conversationId, ct)
                      ?? throw new NotFoundException("Message");

        change(message);
        if (eventOf?.Invoke() is { } integrationEvent)
        {
            await bus.PublishAsync(integrationEvent, ct);
        }

        await db.SaveChangesAsync(ct);
        var dto = (await messageViews.ToDtosAsync([message], ct))[0];
        await live.MessageUpdatedAsync(conversation.ParticipantIds(), dto, ct);
        return dto;
    }
}
