using BeninConnect.Shared.Application;
using BeninConnect.Modules.Services.Application.Commands;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Services.Application.ServiceRequests.Handlers;

public sealed class DeclineServiceRequestHandler(ICurrentUser me, TimeProvider clock, ServiceRequestChanges requestChanges) : IRequestHandler<DeclineServiceRequestCommand, RequestDto>
{
    public Task<RequestDto> Handle(DeclineServiceRequestCommand r, CancellationToken ct) =>
        requestChanges.ChangeAsync(r.Id, x => x.Decline(me.Id, r.Reason, clock.GetUtcNow()), respond: true, ct);
}
