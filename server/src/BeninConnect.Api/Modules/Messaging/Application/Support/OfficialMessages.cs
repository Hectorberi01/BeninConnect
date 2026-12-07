using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Messaging.Contracts;
using BeninConnect.Modules.Messaging.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Messaging.Application.Conversations;
using BeninConnect.Modules.Messaging.Application.Dtos;
using BeninConnect.Modules.Messaging.Contracts.Events;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.IntegrationEvents;

namespace BeninConnect.Modules.Messaging.Application.Support;

/// <summary>Messages du compte officiel : envoi (temps réel, notification, audit) et lecture des messages du membre.</summary>
public sealed class OfficialMessages(IMessagingDb db, IEventBus bus, IChatNotifier live, IAdminSession admin, TimeProvider clock, MessageViews messageViews)
{
    /// <summary>Message du compte officiel : temps réel, notification et push pour le membre, journal d'audit.</summary>
    public async Task<MessageDto> PostAsOfficialAsync(Conversation conversation, Guid official, string content, string auditAction, CancellationToken ct)
    {
        var memberId = SupportConversations.Member(conversation, official);
        var message = conversation.Post(Guid.NewGuid(), official, content, clock.GetUtcNow());
        db.Messages.Add(message);
        await MarkReadAsync(conversation.Id, official, ct);
        await bus.PublishAsync(new MessageSent(conversation.Id, official, [memberId], Text.Excerpt(message.Preview())), ct);
        await db.SaveChangesAsync(ct);

        var dto = (await messageViews.ToDtosAsync([message], ct))[0];
        await live.MessageCreatedAsync([memberId, official], dto, ct);
        await admin.LogAsync(auditAction, "Member", memberId, Text.Excerpt(content), ct);
        return dto;
    }

    public async Task<int> MarkReadAsync(Guid conversationId, Guid official, CancellationToken ct)
    {
        var unread = await db.Messages.Where(m => m.ConversationId == conversationId && m.SenderId != official && !m.IsRead).ToListAsync(ct);
        unread.ForEach(m => m.MarkRead());
        return unread.Count;
    }
}
