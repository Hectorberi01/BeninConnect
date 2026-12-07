using BeninConnect.Modules.Messaging.Contracts;
using BeninConnect.Modules.Messaging.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Messaging.Application.Dtos;
using BeninConnect.Modules.Messaging.Contracts.Events;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.IntegrationEvents;

namespace BeninConnect.Modules.Messaging.Application.Conversations;

/// <summary>Diffusion d'un nouveau message : temps réel et notification.</summary>
public sealed class ConversationBroadcaster(IEventBus bus, IChatNotifier live, ICurrentUser me, MessageViews messageViews)
{
    /// <summary>Notification (et push) des destinataires : AVANT l'enregistrement, pour partir dans la même transaction.</summary>
    public Task NotifyRecipientsAsync(Conversation conversation, Message message, CancellationToken ct)
    {
        var recipients = conversation.Participants.Select(p => p.UserId).Where(id => id != me.Id).ToList();
        return bus.PublishAsync(new MessageSent(conversation.Id, me.Id, recipients, Text.Excerpt(message.Preview())), ct);
    }

    /// <summary>Temps réel pour les participants connectés : APRÈS l'enregistrement.</summary>
    public async Task<MessageDto> BroadcastAsync(Conversation conversation, Message message, CancellationToken ct)
    {
        var dto = (await messageViews.ToDtosAsync([message], ct))[0];
        await live.MessageCreatedAsync(conversation.ParticipantIds(), dto, ct);
        return dto;
    }
}
