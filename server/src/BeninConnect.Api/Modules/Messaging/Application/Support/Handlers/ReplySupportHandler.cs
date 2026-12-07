using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Messaging.Application;

public sealed class ReplySupportHandler(SupportConversations supportConversations, OfficialMessages officialMessages) : IRequestHandler<ReplySupportCommand, MessageDto>
{
    public async Task<MessageDto> Handle(ReplySupportCommand request, CancellationToken ct)
    {
        var (conversation, official) = await supportConversations.LoadAsync(request.ConversationId, ct);
        return await officialMessages.PostAsOfficialAsync(conversation, official, request.Content, "Réponse au supportConversations", ct);
    }
}
