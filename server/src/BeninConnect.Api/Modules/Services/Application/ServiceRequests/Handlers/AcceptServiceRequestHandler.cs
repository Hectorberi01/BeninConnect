using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Services.Application;

public sealed class AcceptServiceRequestHandler(ICurrentUser me, TimeProvider clock, ServiceRequestChanges requestChanges) : IRequestHandler<AcceptServiceRequestCommand, RequestDto>
{
    public Task<RequestDto> Handle(AcceptServiceRequestCommand r, CancellationToken ct) =>
        requestChanges.ChangeAsync(r.Id, x => x.Accept(me.Id, clock.GetUtcNow()), respond: true, ct);
}
