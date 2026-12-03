using BeninConnect.Modules.Feed.Contracts;
using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Messaging.Contracts;
using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Modules.Messaging.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Messaging.Application;

public interface IMessagingDb : IModuleDb
{
    DbSet<Conversation> Conversations { get; }
    DbSet<Message> Messages { get; }
}

public sealed record ConversationDto(Guid Id, IReadOnlyList<Guid> ParticipantIds, DateTimeOffset CreatedAt);

public sealed record AttachmentDto(AttachmentKind Kind, string FileName, string ContentType, long Size, int? DurationMs);

public sealed record MessageDto(
    Guid Id, Guid ConversationId, Guid SenderId, string Content, DateTimeOffset SentAt, bool IsRead, bool IsSimulated,
    IReadOnlyList<ReactionDto> Reactions, DateTimeOffset? EditedAt = null, bool IsDeleted = false, AttachmentDto? Attachment = null,
    Guid? SharedPostId = null, ReplyDto? ReplyTo = null);

/// <summary>Message cité par une réponse : extrait du texte ou type de pièce jointe.</summary>
public sealed record ReplyDto(Guid Id, Guid SenderId, string Excerpt, bool IsDeleted, AttachmentKind? Kind);

/// <summary>Fichier d'une pièce jointe, après contrôle d'accès.</summary>
public sealed record AttachmentDownload(Stream Content, long? Length, string ContentType, string FileName);

/// <summary>Diffusion en temps réel aux participants connectés (SignalR) ; sans effet pour les membres hors ligne.</summary>
public interface IChatNotifier
{
    Task MessageCreatedAsync(IReadOnlyCollection<Guid> userIds, MessageDto message, CancellationToken ct);

    /// <summary>Modification, suppression ou réaction.</summary>
    Task MessageUpdatedAsync(IReadOnlyCollection<Guid> userIds, MessageDto message, CancellationToken ct);

    Task ConversationReadAsync(IReadOnlyCollection<Guid> userIds, Guid conversationId, Guid readerId, CancellationToken ct);
}

/// <summary>IsBlocked : l'un des deux a bloqué l'autre. OtherOnline / OtherLastSeenAt : présence de l'autre participant.</summary>
public sealed record ConversationSummaryDto(
    ConversationDto Conversation, UserDto OtherParticipant, MessageDto? LastMessage, int UnreadCount, bool IsBlocked = false,
    bool OtherOnline = false, DateTimeOffset? OtherLastSeenAt = null);

/// <summary>Membres connectés au temps réel (une ou plusieurs connexions) et dernière déconnexion.</summary>
public interface IPresence
{
    bool IsOnline(Guid userId);

    DateTimeOffset? LastSeen(Guid userId);
}

public static class MessagingMapping
{
    public static List<Guid> ParticipantIds(this Conversation c) => c.Participants.Select(p => p.UserId).ToList();

    public static ConversationDto ToDto(this Conversation c) =>
        new(c.Id, c.Participants.Select(p => p.UserId).ToList(), c.CreatedAt);

    /// <summary>Nécessite l'inclusion de Reactions. replyTo : message cité (sinon pas de citation).</summary>
    public static MessageDto ToDto(this Message m, Message? replyTo = null) =>
        new(m.Id, m.ConversationId, m.SenderId, m.Content, m.SentAt, m.IsRead, m.IsSimulated, m.Reactions.ToDto(), m.EditedAt, m.IsDeleted,
            m.Attachment is { } a ? new AttachmentDto(a.Kind, a.FileName, a.ContentType, a.Size, a.DurationMs) : null, m.SharedPostId,
            replyTo is null ? null : new ReplyDto(replyTo.Id, replyTo.SenderId, replyTo.IsDeleted ? string.Empty : Text.Excerpt(replyTo.Preview(), 120),
                replyTo.IsDeleted, replyTo.Attachment?.Kind));

    /// <summary>Aperçu (notification, liste des conversations) : texte ou type de pièce jointe.</summary>
    public static string Preview(this Message m) => m.Attachment switch
    {
        { Kind: AttachmentKind.Image } => string.IsNullOrEmpty(m.Content) ? "📷 Photo" : $"📷 {m.Content}",
        { Kind: AttachmentKind.Audio } => "🎤 Message vocal",
        { } file => $"📄 {file.FileName}",
        null when m.SharedPostId is not null => string.IsNullOrEmpty(m.Content) ? "📰 Publication partagée" : $"📰 {m.Content}",
        null => m.Content,
    };
}

/// <summary>Messages prêts à afficher, avec leurs citations.</summary>
public sealed class MessageViews(IMessagingDb db)
{
    /// <summary>Messages avec leurs citations (messages cités absents de la liste chargés en une requête).</summary>
    public async Task<List<MessageDto>> ToDtosAsync(IReadOnlyList<Message> messages, CancellationToken ct)
    {
        var known = messages.GroupBy(m => m.Id).ToDictionary(g => g.Key, g => g.First());
        var missing = messages.Where(m => m.ReplyToId is { } id && !known.ContainsKey(id)).Select(m => m.ReplyToId!.Value).Distinct().ToList();
        if (missing.Count > 0)
        {
            foreach (var cited in await db.Messages.AsNoTracking().Where(m => missing.Contains(m.Id)).ToListAsync(ct))
            {
                known[cited.Id] = cited;
            }
        }

        return messages.Select(m => m.ToDto(m.ReplyToId is { } id ? known.GetValueOrDefault(id) : null)).ToList();
    }
}

public sealed record GetConversationsQuery : IQuery<IReadOnlyList<ConversationSummaryDto>>;

public sealed record GetConversationQuery(Guid Id) : IQuery<ConversationSummaryDto>;

public sealed record GetMessagesQuery(Guid ConversationId) : IQuery<IReadOnlyList<MessageDto>>;

/// <summary>PostId : publication partagée (texte facultatif).</summary>
public sealed record SendMessageCommand(Guid ConversationId, string Content, Guid? PostId = null, Guid? ReplyToId = null) : ICommand<MessageDto>, IValidatable
{
    public IEnumerable<(string, string)> Validate() => PostId is not null && string.IsNullOrWhiteSpace(Content)
        ? []
        : Rules.Length(nameof(Content), Content, "Le message", 1, Message.MaxLength);
}

/// <summary>Scénario de démonstration : réponse de l'autre participant, marquée comme simulée (environnement Development uniquement).</summary>
public sealed record ReactToMessageCommand(Guid ConversationId, Guid MessageId, string Emoji) : ICommand<MessageDto>;

public sealed record SimulateReplyCommand(Guid ConversationId, string Content) : ICommand<MessageDto>;

public sealed record MarkConversationReadCommand(Guid ConversationId) : ICommand<int>;

public sealed record EditMessageCommand(Guid ConversationId, Guid MessageId, string Content) : ICommand<MessageDto>, IValidatable
{
    public IEnumerable<(string, string)> Validate() => Rules.Length(nameof(Content), Content, "Le message", 1, Message.MaxLength);
}

public sealed record DeleteMessageCommand(Guid ConversationId, Guid MessageId) : ICommand<MessageDto>;

/// <summary>Photo, PDF ou message vocal (20 Mo), avec une légende facultative. Content doit permettre la lecture répétée.</summary>
public sealed record SendAttachmentCommand(Guid ConversationId, Stream Content, long Length, string? FileName, string? Caption, int? DurationMs,
    Guid? ReplyToId = null)
    : ICommand<MessageDto>, IValidatable
{
    public IEnumerable<(string, string)> Validate()
    {
        if ((Caption?.Length ?? 0) > Message.MaxLength)
        {
            yield return (nameof(Caption), $"Le message ne doit pas dépasser {Message.MaxLength} caractères.");
        }
    }
}

/// <summary>Téléchargement réservé aux participants de la conversation.</summary>
/// <summary>UserId : membre authentifié par son jeton ou par le lien signé.</summary>
/// <summary>Jeton du membre, ou lien signé (UserId, Expires, Signature) créé par GetAttachmentLinkQuery.</summary>
public sealed record GetAttachmentQuery(Guid MessageId, Guid? UserId = null, long? Expires = null, string? Signature = null) : IQuery<AttachmentDownload>;

/// <summary>Lien signé de courte durée vers une pièce jointe (image, audio, PDF ouverts sans en-tête).</summary>
public sealed record GetAttachmentLinkQuery(Guid MessageId) : IQuery<AttachmentLinkDto>;

public sealed record AttachmentLinkDto(string Url, DateTimeOffset ExpiresAt);

/// <summary>Signature des liens de pièces jointes (le jeton de session n'est jamais mis dans une URL).</summary>
public interface IAttachmentLinks
{
    AttachmentLinkDto Create(Guid messageId, Guid userId);

    /// <summary>Membre du lien, ou null si la signature est fausse ou expirée.</summary>
    Guid? Verify(Guid messageId, Guid? userId, long? expires, string? signature);
}

public sealed record StartDirectConversationCommand(Guid OtherUserId) : ICommand<ConversationDto>;

public sealed record GetUnreadMessageCountQuery : IQuery<CountDto>;

/// <summary>Retire la discussion de ma liste (pour moi seulement) ; elle revient si un nouveau message arrive.</summary>
public sealed record DeleteConversationCommand(Guid ConversationId) : ICommand<CountDto>;

public sealed class GetConversationsHandler(IMessagingDb db, ICurrentUser me, ConversationSummaries summaries) : IRequestHandler<GetConversationsQuery, IReadOnlyList<ConversationSummaryDto>>
{
    public async Task<IReadOnlyList<ConversationSummaryDto>> Handle(GetConversationsQuery request, CancellationToken ct)
    {
        var conversations = await db.Conversations.AsNoTracking().Include(c => c.Participants)
            .Where(c => c.Participants.Any(p => p.UserId == me.Id))
            .ToListAsync(ct);

        var items = await summaries.BuildAsync(conversations, ct);
        // Discussion supprimée : masquée tant qu'aucun nouveau message n'est arrivé
        return items
            .Where(s => s.LastMessage is not null || conversations.First(c => c.Id == s.Conversation.Id).ClearedAtFor(me.Id) is null)
            .OrderByDescending(s => s.LastMessage?.SentAt ?? s.Conversation.CreatedAt).ToList();
    }
}

public sealed class GetConversationHandler(ConversationStore conversationStore, ConversationSummaries summaries) : IRequestHandler<GetConversationQuery, ConversationSummaryDto>
{
    public async Task<ConversationSummaryDto> Handle(GetConversationQuery request, CancellationToken ct)
    {
        var conversation = await conversationStore.LoadMineAsync(request.Id, ct);
        return (await summaries.BuildAsync([conversation], ct)).Single();
    }
}

public sealed class GetMessagesHandler(IMessagingDb db, ICurrentUser me, ConversationStore conversationStore, MessageViews messageViews) : IRequestHandler<GetMessagesQuery, IReadOnlyList<MessageDto>>
{
    public async Task<IReadOnlyList<MessageDto>> Handle(GetMessagesQuery request, CancellationToken ct)
    {
        var conversation = await conversationStore.LoadMineAsync(request.ConversationId, ct);
        var since = conversation.ClearedAtFor(me.Id) ?? DateTimeOffset.MinValue;
        var messages = await db.Messages.AsNoTracking().Include(m => m.Reactions)
            .Where(m => m.ConversationId == request.ConversationId && m.SentAt > since)
            .OrderBy(m => m.SentAt).ToListAsync(ct);
        return await messageViews.ToDtosAsync(messages, ct);
    }
}

public sealed class SendMessageHandler(IMessagingDb db, IPostVisibility postVisibility, ICurrentUser me, TimeProvider clock, ConversationStore conversationStore, ConversationBroadcaster broadcaster) : IRequestHandler<SendMessageCommand, MessageDto>
{
    public async Task<MessageDto> Handle(SendMessageCommand request, CancellationToken ct)
    {
        var conversation = await conversationStore.LoadWritableAsync(request.ConversationId, ct);
        if (request.PostId is { } postId && !await postVisibility.CanSeePostAsync(postId, ct))
        {
            throw new NotFoundException("Publication");
        }

        var replyTo = await conversationStore.ReplyTargetAsync(conversation, request.ReplyToId, ct);
        var message = conversation.Post(Guid.NewGuid(), me.Id, request.Content, clock.GetUtcNow(), sharedPostId: request.PostId, replyTo: replyTo);
        db.Messages.Add(message);
        await db.SaveChangesAsync(ct);

        return await broadcaster.AnnounceAsync(conversation, message, ct);
    }
}

public sealed class SendAttachmentHandler(IMessagingDb db, IMediaModule media, IEventBus bus, ICurrentUser me, TimeProvider clock, ConversationStore conversationStore, ConversationBroadcaster broadcaster) : IRequestHandler<SendAttachmentCommand, MessageDto>
{
    public async Task<MessageDto> Handle(SendAttachmentCommand request, CancellationToken ct)
    {
        var conversation = await conversationStore.LoadWritableAsync(request.ConversationId, ct);
        var replyTo = await conversationStore.ReplyTargetAsync(conversation, request.ReplyToId, ct);
        var stored = await media.SaveAttachmentAsync(request.Content, request.Length, ct);
        var kind = Enum.Parse<AttachmentKind>(stored.Kind);
        var fallback = kind switch { AttachmentKind.Audio => "Message vocal", AttachmentKind.Image => "Photo", _ => "Document" };
        var attachment = new MessageAttachment(stored.Name, kind, MessageAttachment.CleanFileName(request.FileName, fallback), stored.ContentType,
            stored.Size, kind == AttachmentKind.Audio && request.DurationMs is > 0 ? request.DurationMs : null);

        try
        {
            var message = conversation.Post(Guid.NewGuid(), me.Id, request.Caption ?? string.Empty, clock.GetUtcNow(), attachment: attachment, replyTo: replyTo);
            db.Messages.Add(message);
            await db.SaveChangesAsync(ct);
            return await broadcaster.AnnounceAsync(conversation, message, ct);
        }
        catch
        {
            await bus.PublishAsync(new AttachmentsReleased([stored.Name]), ct); // message refusé : fichier orphelin effacé
            throw;
        }
    }
}

public sealed class GetAttachmentHandler(IMessagingDb db, IMediaModule media, IAttachmentLinks links, ICurrentUser me, ConversationStore conversationStore) : IRequestHandler<GetAttachmentQuery, AttachmentDownload>
{
    public async Task<AttachmentDownload> Handle(GetAttachmentQuery request, CancellationToken ct)
    {
        // Jeton du membre, sinon lien signé valide (401 dans les autres cas)
        var userId = (request.Signature is null
                         ? me.IsAuthenticated ? me.Id : (Guid?)null
                         : links.Verify(request.MessageId, request.UserId, request.Expires, request.Signature))
                     ?? throw new UnauthorizedAccessException("Lien expiré ou invalide.");
        var message = await db.Messages.AsNoTracking().FirstOrDefaultAsync(m => m.Id == request.MessageId, ct);
        if (message?.Attachment is not { } attachment)
        {
            throw new NotFoundException("Pièce jointe");
        }

        await conversationStore.LoadForAsync(message.ConversationId, userId, ct); // participants uniquement (404 sinon)
        var file = await media.OpenAttachmentAsync(attachment.Name, ct) ?? throw new NotFoundException("Pièce jointe");
        return new AttachmentDownload(file.Content, file.Length, file.ContentType, attachment.FileName);
    }
}

public sealed class GetAttachmentLinkHandler(IMessagingDb db, ICurrentUser me, IAttachmentLinks links, ConversationStore conversationStore) : IRequestHandler<GetAttachmentLinkQuery, AttachmentLinkDto>
{
    public async Task<AttachmentLinkDto> Handle(GetAttachmentLinkQuery request, CancellationToken ct)
    {
        var message = await db.Messages.AsNoTracking().FirstOrDefaultAsync(m => m.Id == request.MessageId, ct);
        if (message?.Attachment is null)
        {
            throw new NotFoundException("Pièce jointe");
        }

        await conversationStore.LoadMineAsync(message.ConversationId, ct);
        return links.Create(message.Id, me.Id);
    }
}

public sealed class SimulateReplyHandler(IMessagingDb db, IChatNotifier live, ICurrentUser me, TimeProvider clock, ConversationStore conversationStore) : IRequestHandler<SimulateReplyCommand, MessageDto>
{
    public async Task<MessageDto> Handle(SimulateReplyCommand request, CancellationToken ct)
    {
        var conversation = await conversationStore.LoadMineAsync(request.ConversationId, ct);
        var other = conversation.Participants.First(p => p.UserId != me.Id).UserId;
        var message = conversation.Post(Guid.NewGuid(), other, request.Content, clock.GetUtcNow(), isSimulated: true);
        db.Messages.Add(message);
        await db.SaveChangesAsync(ct);
        var dto = message.ToDto();
        await live.MessageCreatedAsync(conversation.ParticipantIds(), dto, ct);
        return dto;
    }
}

public sealed class ReactToMessageHandler(ICurrentUser me, TimeProvider clock, MessageEditor messageEditor) : IRequestHandler<ReactToMessageCommand, MessageDto>
{
    public Task<MessageDto> Handle(ReactToMessageCommand request, CancellationToken ct) =>
        messageEditor.ChangeAsync(request.ConversationId, request.MessageId, m => m.React(me.Id, request.Emoji, clock.GetUtcNow()), ct);
}

public sealed class EditMessageHandler(ICurrentUser me, TimeProvider clock, MessageEditor messageEditor) : IRequestHandler<EditMessageCommand, MessageDto>
{
    public Task<MessageDto> Handle(EditMessageCommand request, CancellationToken ct) =>
        messageEditor.ChangeAsync(request.ConversationId, request.MessageId, m => m.Edit(me.Id, request.Content, clock.GetUtcNow()), ct);
}

public sealed class DeleteMessageHandler(IEventBus bus, ICurrentUser me, MessageEditor messageEditor) : IRequestHandler<DeleteMessageCommand, MessageDto>
{
    public async Task<MessageDto> Handle(DeleteMessageCommand request, CancellationToken ct)
    {
        string? file = null;
        var dto = await messageEditor.ChangeAsync(request.ConversationId, request.MessageId, m => file = m.Delete(me.Id), ct);
        if (file is not null)
        {
            await bus.PublishAsync(new AttachmentsReleased([file]), ct);
        }

        return dto;
    }
}

public sealed class MarkConversationReadHandler(IMessagingDb db, IChatNotifier live, ICurrentUser me, ConversationStore conversationStore) : IRequestHandler<MarkConversationReadCommand, int>
{
    public async Task<int> Handle(MarkConversationReadCommand request, CancellationToken ct)
    {
        var conversation = await conversationStore.LoadMineAsync(request.ConversationId, ct);
        var unread = await db.Messages
            .Where(m => m.ConversationId == request.ConversationId && m.SenderId != me.Id && !m.IsRead)
            .ToListAsync(ct);

        foreach (var message in unread)
        {
            message.MarkRead();
        }

        await db.SaveChangesAsync(ct);
        if (unread.Count > 0)
        {
            await live.ConversationReadAsync(conversation.ParticipantIds(), conversation.Id, me.Id, ct);
        }

        return unread.Count;
    }
}

public sealed class StartDirectConversationHandler(IMessagingDb db, IMemberDirectory memberDirectory, IMemberRelations memberRelations, ICurrentUser me, TimeProvider clock, OfficialConversations official, BlockCheck blockCheck) : IRequestHandler<StartDirectConversationCommand, ConversationDto>
{
    public async Task<ConversationDto> Handle(StartDirectConversationCommand request, CancellationToken ct)
    {
        var other = (await memberDirectory.GetUsersAsync([request.OtherUserId], ct)).GetValueOrDefault(request.OtherUserId)
                    ?? throw new NotFoundException("Membre");
        if (other.IsOfficial)
        {
            return await official.OpenAsync(me.Id, ct); // écrire au compte officiel = support
        }

        await blockCheck.EnsureNotBlockedAsync([request.OtherUserId], ct);

        var existing = await db.Conversations.AsNoTracking().Include(c => c.Participants)
            .Where(c => c.Participants.Count == 2
                        && c.Participants.Any(p => p.UserId == me.Id)
                        && c.Participants.Any(p => p.UserId == request.OtherUserId))
            .FirstOrDefaultAsync(ct);

        if (existing is not null)
        {
            return existing.ToDto();
        }

        if (!await memberRelations.AcceptsNewMessagesAsync(request.OtherUserId, ct))
        {
            throw new DomainException($"{other.FirstName} n'accepte pas de nouveaux messages.");
        }

        var conversation = Conversation.CreateDirect(Guid.NewGuid(), me.Id, request.OtherUserId, clock.GetUtcNow());
        db.Conversations.Add(conversation);
        await db.SaveChangesAsync(ct);
        return conversation.ToDto();
    }
}

public sealed class GetUnreadMessageCountHandler(IMessagingDb db, ICurrentUser me) : IRequestHandler<GetUnreadMessageCountQuery, CountDto>
{
    public async Task<CountDto> Handle(GetUnreadMessageCountQuery request, CancellationToken ct)
    {
        var mine = db.Conversations.SelectMany(c => c.Participants).Where(p => p.UserId == me.Id);
        return new CountDto(await db.Messages.CountAsync(m => m.SenderId != me.Id && !m.IsRead
            && mine.Any(p => p.ConversationId == m.ConversationId && (p.ClearedAt == null || m.SentAt > p.ClearedAt)), ct));
    }
}

public sealed class DeleteConversationHandler(IMessagingDb db, ICurrentUser me, TimeProvider clock, ConversationStore conversationStore) : IRequestHandler<DeleteConversationCommand, CountDto>
{
    public async Task<CountDto> Handle(DeleteConversationCommand request, CancellationToken ct)
    {
        var conversation = await conversationStore.LoadMineAsync(request.ConversationId, ct);
        conversation.ClearFor(me.Id, clock.GetUtcNow());
        await db.SaveChangesAsync(ct);
        return new CountDto(1);
    }
}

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

/// <summary>Diffusion d'un nouveau message : temps réel et notification.</summary>
public sealed class ConversationBroadcaster(IEventBus bus, IChatNotifier live, ICurrentUser me, MessageViews messageViews)
{
    /// <summary>Temps réel pour les participants connectés, notification (et push) pour les destinataires.</summary>
    public async Task<MessageDto> AnnounceAsync(Conversation conversation, Message message, CancellationToken ct)
    {
        var recipients = conversation.Participants.Select(p => p.UserId).Where(id => id != me.Id).ToList();
        var dto = (await messageViews.ToDtosAsync([message], ct))[0];
        await live.MessageCreatedAsync(conversation.ParticipantIds(), dto, ct);
        await bus.PublishAsync(new MessageSent(conversation.Id, me.Id, recipients, Text.Excerpt(message.Preview())), ct);
        return dto;
    }
}

/// <summary>Modification d'un message existant (réaction, édition, suppression) puis diffusion aux participants connectés.</summary>
public sealed class MessageEditor(IMessagingDb db, ConversationStore conversationStore, IChatNotifier live, MessageViews messageViews)
{
    /// <summary>Modifie un message de la conversation puis prévient les participants connectés.</summary>
    public async Task<MessageDto> ChangeAsync(Guid conversationId, Guid messageId, Action<Message> change, CancellationToken ct)
    {
        var conversation = await conversationStore.LoadMineAsync(conversationId, ct);
        var message = await db.Messages.Include(m => m.Reactions)
                          .FirstOrDefaultAsync(m => m.Id == messageId && m.ConversationId == conversationId, ct)
                      ?? throw new NotFoundException("Message");

        change(message);
        await db.SaveChangesAsync(ct);
        var dto = (await messageViews.ToDtosAsync([message], ct))[0];
        await live.MessageUpdatedAsync(conversation.ParticipantIds(), dto, ct);
        return dto;
    }
}

/// <summary>Refus d'échanger avec un membre bloqué (dans un sens ou dans l'autre).</summary>
public sealed class BlockCheck(IMemberRelations memberRelations, ICurrentUser me)
{
    public async Task EnsureNotBlockedAsync(IEnumerable<Guid> participants, CancellationToken ct)
    {
        var blocked = await memberRelations.GetBlockedRelationsAsync(me.Id, ct);
        if (participants.Any(blocked.Contains))
        {
            throw new DomainException("Vous ne pouvez plus échanger de messages avec ce membre.");
        }
    }
}

/// <summary>Liste des discussions vue par le membre connecté : interlocuteur, dernier message, non lus, présence.</summary>
public sealed class ConversationSummaries(IMessagingDb db, IMemberDirectory memberDirectory, IMemberRelations memberRelations, IPresence presence, ICurrentUser me)
{
    public async Task<List<ConversationSummaryDto>> BuildAsync(IReadOnlyList<Conversation> conversations, CancellationToken ct)
    {
        var ids = conversations.Select(c => c.Id).ToList();
        var otherIds = conversations.SelectMany(c => c.Participants).Select(p => p.UserId).Where(id => id != me.Id).Distinct().ToList();
        var users = await memberDirectory.GetUsersForViewerAsync(me.Id, otherIds, ct);
        var blocked = await memberRelations.GetBlockedRelationsAsync(me.Id, ct);

        // Métadonnées seulement (sans le texte chiffré) ; le dernier message visible est chargé ensuite
        var meta = await db.Messages.AsNoTracking().Where(m => ids.Contains(m.ConversationId))
            .Select(m => new { m.Id, m.ConversationId, m.SenderId, m.SentAt, m.IsRead }).ToListAsync(ct);
        var byConversation = meta.GroupBy(m => m.ConversationId).ToDictionary(g => g.Key, g => g.ToList());
        var lastIds = conversations.Select(c =>
            {
                var since = c.ClearedAtFor(me.Id) ?? DateTimeOffset.MinValue;
                return (byConversation.GetValueOrDefault(c.Id) ?? []).Where(m => m.SentAt > since).MaxBy(m => m.SentAt)?.Id;
            })
            .OfType<Guid>().ToList();
        var lastMessages = await db.Messages.AsNoTracking().Where(m => lastIds.Contains(m.Id)).ToDictionaryAsync(m => m.ConversationId, ct);

        var result = new List<ConversationSummaryDto>();
        foreach (var c in conversations)
        {
            var otherId = c.Participants.Select(p => p.UserId).FirstOrDefault(id => id != me.Id);
            if (!users.TryGetValue(otherId, out var other))
            {
                continue;
            }

            var since = c.ClearedAtFor(me.Id) ?? DateTimeOffset.MinValue;
            var list = (byConversation.GetValueOrDefault(c.Id) ?? []).Where(m => m.SentAt > since).ToList();
            result.Add(new ConversationSummaryDto(
                c.ToDto(),
                other,
                lastMessages.GetValueOrDefault(c.Id)?.ToDto(),
                list.Count(m => m.SenderId != me.Id && !m.IsRead),
                blocked.Contains(otherId),
                presence.IsOnline(otherId),
                presence.LastSeen(otherId)));
        }

        return result;
    }
}
