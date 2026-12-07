using BeninConnect.Shared.Application;
using BeninConnect.Modules.Services.Application.Commands;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Services.Application.ServiceRequests.Handlers;

public sealed class AcceptServiceRequestHandler(ICurrentUser me, TimeProvider clock, ServiceRequestChanges requestChanges) : IRequestHandler<AcceptServiceRequestCommand, RequestDto>
{
    public Task<RequestDto> Handle(AcceptServiceRequestCommand r, CancellationToken ct) =>
        requestChanges.ChangeAsync(r.Id, x => x.Accept(me.Id, clock.GetUtcNow()), respond: true, ct);
}
