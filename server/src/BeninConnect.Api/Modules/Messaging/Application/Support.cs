using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Messaging.Contracts;
using BeninConnect.Modules.Messaging.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Messaging.Application;

// Support : discussion de chaque membre avec le compte officiel, traitée par l'équipe depuis la console.

/// <summary>Ouvre (ou crée) la discussion du membre avec le compte officiel.</summary>
public sealed record OpenSupportConversationCommand : ICommand<ConversationDto>;

/// <summary>UnreadCount : messages du membre pas encore lus par l'équipe.</summary>
public sealed record SupportConversationDto(Guid Id, UserDto Member, MessageDto? LastMessage, int UnreadCount, DateTimeOffset UpdatedAt);

public sealed record SupportThreadDto(Guid Id, UserDto Member, Guid OfficialId, IReadOnlyList<MessageDto> Messages);

public sealed record GetSupportConversationsQuery(bool UnreadOnly) : IQuery<IReadOnlyList<SupportConversationDto>>;

public sealed record GetSupportThreadQuery(Guid ConversationId) : IQuery<SupportThreadDto>;

public sealed record GetSupportUnreadCountQuery : IQuery<CountDto>;

public sealed record ReplySupportCommand(Guid ConversationId, string Content) : ICommand<MessageDto>, IValidatable
{
    public IEnumerable<(string, string)> Validate() => Rules.Length(nameof(Content), Content, "La réponse", 1, Message.MaxLength);
}

public sealed record MarkSupportReadCommand(Guid ConversationId) : ICommand<CountDto>;

/// <summary>Console : le compte officiel écrit le premier à un membre (discussion créée au besoin).</summary>
public sealed record StartSupportCommand(Guid UserId, string Content) : ICommand<SupportThreadDto>, IValidatable
{
    public IEnumerable<(string, string)> Validate() => Rules.Length(nameof(Content), Content, "Le message", 1, Message.MaxLength);
}

public sealed class OpenSupportConversationHandler(OfficialConversations official, ICurrentUser me) : IRequestHandler<OpenSupportConversationCommand, ConversationDto>
{
    public Task<ConversationDto> Handle(OpenSupportConversationCommand request, CancellationToken ct) => official.OpenAsync(me.Id, ct);
}

/// <summary>Discussion d'un membre avec le compte officiel (support), créée au besoin.</summary>
public sealed class OfficialConversations(IMessagingDb db, IOfficialAccount officialAccount, TimeProvider clock)
{
    public async Task<ConversationDto> OpenAsync(Guid memberId, CancellationToken ct)
    {
        var official = await officialAccount.GetOfficialAccountAsync(ct);
        if (official == memberId)
        {
            throw new DomainException("Le compte officiel ne peut pas s'écrire à lui-même.");
        }

        var existing = await db.Conversations.AsNoTracking().Include(c => c.Participants)
            .Where(c => c.Participants.Count == 2 && c.Participants.Any(p => p.UserId == memberId) && c.Participants.Any(p => p.UserId == official))
            .FirstOrDefaultAsync(ct);
        if (existing is not null)
        {
            return existing.ToDto();
        }

        var conversation = Conversation.CreateDirect(Guid.NewGuid(), memberId, official, clock.GetUtcNow());
        db.Conversations.Add(conversation);
        await db.SaveChangesAsync(ct);
        return conversation.ToDto();
    }
}

public sealed class GetSupportConversationsHandler(IMessagingDb db, IMemberDirectory memberDirectory, IOfficialAccount officialAccount) : IRequestHandler<GetSupportConversationsQuery, IReadOnlyList<SupportConversationDto>>
{
    public async Task<IReadOnlyList<SupportConversationDto>> Handle(GetSupportConversationsQuery request, CancellationToken ct)
    {
        var official = await officialAccount.GetOfficialAccountAsync(ct);
        var conversations = await db.Conversations.AsNoTracking().Include(c => c.Participants)
            .Where(c => c.Participants.Any(p => p.UserId == official)).ToListAsync(ct);
        var ids = conversations.Select(c => c.Id).ToList();

        // Métadonnées seulement, puis le dernier message de chaque discussion
        var meta = await db.Messages.AsNoTracking().Where(m => ids.Contains(m.ConversationId))
            .Select(m => new { m.Id, m.ConversationId, m.SenderId, m.SentAt, m.IsRead }).ToListAsync(ct);
        var byConversation = meta.GroupBy(m => m.ConversationId).ToDictionary(g => g.Key, g => g.ToList());
        var lastIds = byConversation.Values.Select(list => list.MaxBy(m => m.SentAt)!.Id).ToList();
        var last = await db.Messages.AsNoTracking().Include(m => m.Reactions).Where(m => lastIds.Contains(m.Id)).ToDictionaryAsync(m => m.ConversationId, ct);

        var memberIds = conversations.Select(c => SupportConversations.Member(c, official)).ToList();
        var users = await memberDirectory.GetUsersAsync(memberIds, ct);

        return conversations
            .Where(c => byConversation.ContainsKey(c.Id) && users.ContainsKey(SupportConversations.Member(c, official)))
            .Select(c =>
            {
                var unread = byConversation[c.Id].Count(m => m.SenderId != official && !m.IsRead);
                var message = last.GetValueOrDefault(c.Id);
                return new SupportConversationDto(c.Id, users[SupportConversations.Member(c, official)], message?.ToDto(), unread, message?.SentAt ?? c.CreatedAt);
            })
            .Where(s => !request.UnreadOnly || s.UnreadCount > 0)
            .OrderByDescending(s => s.UnreadCount > 0).ThenByDescending(s => s.UpdatedAt)
            .ToList();
    }
}

public sealed class GetSupportThreadHandler(SupportThreadReader threads) : IRequestHandler<GetSupportThreadQuery, SupportThreadDto>
{
    public Task<SupportThreadDto> Handle(GetSupportThreadQuery request, CancellationToken ct) => threads.ReadAsync(request.ConversationId, ct);
}

/// <summary>Fil de support complet : membre, compte officiel, messages.</summary>
public sealed class SupportThreadReader(IMessagingDb db, IMemberDirectory memberDirectory, SupportConversations supportConversations, MessageViews messageViews)
{
    public async Task<SupportThreadDto> ReadAsync(Guid conversationId, CancellationToken ct)
    {
        var (conversation, official) = await supportConversations.LoadAsync(conversationId, ct);
        var memberId = SupportConversations.Member(conversation, official);
        var member = (await memberDirectory.GetUsersAsync([memberId], ct)).GetValueOrDefault(memberId) ?? throw new NotFoundException("Membre");
        var messages = await db.Messages.AsNoTracking().Include(m => m.Reactions)
            .Where(m => m.ConversationId == conversation.Id).OrderBy(m => m.SentAt).ToListAsync(ct);
        return new SupportThreadDto(conversation.Id, member, official, await messageViews.ToDtosAsync(messages, ct));
    }
}

public sealed class GetSupportUnreadCountHandler(IMessagingDb db, IOfficialAccount officialAccount) : IRequestHandler<GetSupportUnreadCountQuery, CountDto>
{
    public async Task<CountDto> Handle(GetSupportUnreadCountQuery request, CancellationToken ct)
    {
        var official = await officialAccount.GetOfficialAccountAsync(ct);
        var support = db.Conversations.Where(c => c.Participants.Any(p => p.UserId == official)).Select(c => c.Id);
        return new CountDto(await db.Messages.CountAsync(m => support.Contains(m.ConversationId) && m.SenderId != official && !m.IsRead, ct));
    }
}

public sealed class ReplySupportHandler(SupportConversations supportConversations, OfficialMessages officialMessages) : IRequestHandler<ReplySupportCommand, MessageDto>
{
    public async Task<MessageDto> Handle(ReplySupportCommand request, CancellationToken ct)
    {
        var (conversation, official) = await supportConversations.LoadAsync(request.ConversationId, ct);
        return await officialMessages.PostAsOfficialAsync(conversation, official, request.Content, "Réponse au supportConversations", ct);
    }
}

public sealed class StartSupportHandler(IMessagingDb db, IMemberDirectory memberDirectory, IOfficialAccount officialAccount, TimeProvider clock, SupportThreadReader threads, OfficialMessages officialMessages) : IRequestHandler<StartSupportCommand, SupportThreadDto>
{
    public async Task<SupportThreadDto> Handle(StartSupportCommand request, CancellationToken ct)
    {
        var official = await officialAccount.GetOfficialAccountAsync(ct);
        var member = (await memberDirectory.GetUsersAsync([request.UserId], ct)).GetValueOrDefault(request.UserId);
        if (member is null || member.IsOfficial)
        {
            throw new NotFoundException("Membre");
        }

        var conversation = await db.Conversations.Include(c => c.Participants)
            .FirstOrDefaultAsync(c => c.Participants.Count == 2 && c.Participants.Any(p => p.UserId == member.Id) && c.Participants.Any(p => p.UserId == official), ct);
        if (conversation is null)
        {
            conversation = Conversation.CreateDirect(Guid.NewGuid(), official, member.Id, clock.GetUtcNow());
            db.Conversations.Add(conversation);
        }

        await officialMessages.PostAsOfficialAsync(conversation, official, request.Content, "Message du compte officiel", ct);
        return await threads.ReadAsync(conversation.Id, ct);
    }
}

public sealed class MarkSupportReadHandler(IMessagingDb db, IChatNotifier live, SupportConversations supportConversations, OfficialMessages officialMessages) : IRequestHandler<MarkSupportReadCommand, CountDto>
{
    public async Task<CountDto> Handle(MarkSupportReadCommand request, CancellationToken ct)
    {
        var (conversation, official) = await supportConversations.LoadAsync(request.ConversationId, ct);
        var count = await officialMessages.MarkReadAsync(conversation.Id, official, ct);
        await db.SaveChangesAsync(ct);
        if (count > 0)
        {
            await live.ConversationReadAsync([SupportConversations.Member(conversation, official)], conversation.Id, official, ct);
        }

        return new CountDto(count);
    }
}

/// <summary>Outils communs aux handlers de ce cas d'usage.</summary>
/// <summary>Discussions du compte officiel (support) et membre concerné.</summary>
public sealed class SupportConversations(IMessagingDb db, IOfficialAccount officialAccount)
{
    /// <summary>Discussions du compte officiel uniquement (404 sinon).</summary>
    public async Task<(Conversation Conversation, Guid Official)> LoadAsync(Guid id, CancellationToken ct)
    {
        var official = await officialAccount.GetOfficialAccountAsync(ct);
        var conversation = await db.Conversations.Include(c => c.Participants).FirstOrDefaultAsync(c => c.Id == id, ct);
        return conversation is not null && conversation.Includes(official) ? (conversation, official) : throw new NotFoundException("Discussion");
    }

    public static Guid Member(Conversation c, Guid official) => c.Participants.Select(p => p.UserId).FirstOrDefault(id => id != official);
}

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
        await db.SaveChangesAsync(ct);

        var dto = (await messageViews.ToDtosAsync([message], ct))[0];
        await live.MessageCreatedAsync([memberId, official], dto, ct);
        await bus.PublishAsync(new MessageSent(conversation.Id, official, [memberId], Text.Excerpt(message.Preview())), ct);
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
