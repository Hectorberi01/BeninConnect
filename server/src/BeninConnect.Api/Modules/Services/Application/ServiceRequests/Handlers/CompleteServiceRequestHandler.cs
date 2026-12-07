using BeninConnect.Shared.Application;
using BeninConnect.Modules.Services.Application.Commands;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Services.Application.ServiceRequests.Handlers;

public sealed class CompleteServiceRequestHandler(ICurrentUser me, TimeProvider clock, ServiceRequestChanges requestChanges) : IRequestHandler<CompleteServiceRequestCommand, RequestDto>
{
    public Task<RequestDto> Handle(CompleteServiceRequestCommand r, CancellationToken ct) =>
        requestChanges.ChangeAsync(r.Id, x => x.Complete(me.Id, clock.GetUtcNow()), respond: false, ct);
}
