using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Messaging.Application;

public sealed class GetConversationHandler(ConversationStore conversationStore, ConversationSummaries summaries) : IRequestHandler<GetConversationQuery, ConversationSummaryDto>
{
    public async Task<ConversationSummaryDto> Handle(GetConversationQuery request, CancellationToken ct)
    {
        var conversation = await conversationStore.LoadMineAsync(request.Id, ct);
        return (await summaries.BuildAsync([conversation], ct)).Single();
    }
}
