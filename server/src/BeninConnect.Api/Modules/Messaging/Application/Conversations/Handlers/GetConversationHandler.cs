using BeninConnect.Shared.Application;
using BeninConnect.Modules.Messaging.Application.Dtos;
using BeninConnect.Modules.Messaging.Application.Queries;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Messaging.Application.Conversations.Handlers;

public sealed class GetConversationHandler(ConversationStore conversationStore, ConversationSummaries summaries) : IRequestHandler<GetConversationQuery, ConversationSummaryDto>
{
    public async Task<ConversationSummaryDto> Handle(GetConversationQuery request, CancellationToken ct)
    {
        var conversation = await conversationStore.LoadMineAsync(request.Id, ct);
        return (await summaries.BuildAsync([conversation], ct)).Single();
    }
}
