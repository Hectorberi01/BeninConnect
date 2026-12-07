using BeninConnect.Shared.Application;
using BeninConnect.Modules.Messaging.Application.Commands;
using BeninConnect.Modules.Messaging.Application.Dtos;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Messaging.Application.Support.Handlers;

// Support : discussion de chaque membre avec le compte officiel, traitée par l'équipe depuis la console.
public sealed class OpenSupportConversationHandler(OfficialConversations official, ICurrentUser me) : IRequestHandler<OpenSupportConversationCommand, ConversationDto>
{
    public Task<ConversationDto> Handle(OpenSupportConversationCommand request, CancellationToken ct) => official.OpenAsync(me.Id, ct);
}
