using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Messaging.Application;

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
