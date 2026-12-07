using BeninConnect.Shared.Application;
using BeninConnect.Modules.Messaging.Application.Dtos;
using BeninConnect.Modules.Messaging.Application.Queries;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Messaging.Application.Support.Handlers;

public sealed class GetSupportThreadHandler(SupportThreadReader threads) : IRequestHandler<GetSupportThreadQuery, SupportThreadDto>
{
    public Task<SupportThreadDto> Handle(GetSupportThreadQuery request, CancellationToken ct) => threads.ReadAsync(request.ConversationId, ct);
}
