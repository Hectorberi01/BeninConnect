using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Messaging.Application;

public sealed class GetSupportThreadHandler(SupportThreadReader threads) : IRequestHandler<GetSupportThreadQuery, SupportThreadDto>
{
    public Task<SupportThreadDto> Handle(GetSupportThreadQuery request, CancellationToken ct) => threads.ReadAsync(request.ConversationId, ct);
}
