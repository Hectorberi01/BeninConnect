using BeninConnect.Shared.Application;
using BeninConnect.Modules.Services.Application.Commands;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Services.Application.ServiceRequests.Handlers;

public sealed class CancelServiceRequestHandler(ICurrentUser me, TimeProvider clock, ServiceRequestChanges requestChanges) : IRequestHandler<CancelServiceRequestCommand, RequestDto>
{
    public Task<RequestDto> Handle(CancelServiceRequestCommand r, CancellationToken ct) =>
        requestChanges.ChangeAsync(r.Id, x => x.Cancel(me.Id, clock.GetUtcNow()), respond: false, ct);
}
