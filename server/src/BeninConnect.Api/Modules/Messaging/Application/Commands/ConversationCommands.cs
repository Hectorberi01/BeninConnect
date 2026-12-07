using BeninConnect.Modules.Messaging.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Messaging.Application.Dtos;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Messaging.Application.Commands;

/// <summary>PostId : publication partagée (texte facultatif).</summary>
public sealed record SendMessageCommand(Guid ConversationId, string Content, Guid? PostId = null, Guid? ReplyToId = null) : ICommand<MessageDto>, IValidatable
{
    public IEnumerable<(string, string)> Validate() => PostId is not null && string.IsNullOrWhiteSpace(Content)
        ? []
        : Rules.Length(nameof(Content), Content, "Le message", 1, Message.MaxLength);
}

public sealed record ReactToMessageCommand(Guid ConversationId, Guid MessageId, string Emoji) : ICommand<MessageDto>;

/// <summary>Scénario de démonstration : réponse de l'autre participant, marquée comme simulée (environnement Development uniquement).</summary>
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

public sealed record StartDirectConversationCommand(Guid OtherUserId) : ICommand<ConversationDto>;

/// <summary>Retire la discussion de ma liste (pour moi seulement) ; elle revient si un nouveau message arrive.</summary>
public sealed record DeleteConversationCommand(Guid ConversationId) : ICommand<CountDto>;
