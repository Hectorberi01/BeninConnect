using BeninConnect.Modules.Messaging.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Messaging.Application.Dtos;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Messaging.Application.Commands;

/// <summary>Ouvre (ou crée) la discussion du membre avec le compte officiel.</summary>
public sealed record OpenSupportConversationCommand : ICommand<ConversationDto>;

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
