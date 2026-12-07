using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Messaging.Application;

// Support : discussion de chaque membre avec le compte officiel, traitée par l'équipe depuis la console.
public sealed class OpenSupportConversationHandler(OfficialConversations official, ICurrentUser me) : IRequestHandler<OpenSupportConversationCommand, ConversationDto>
{
    public Task<ConversationDto> Handle(OpenSupportConversationCommand request, CancellationToken ct) => official.OpenAsync(me.Id, ct);
}
