using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Services.Application;

public sealed class CancelServiceRequestHandler(ICurrentUser me, TimeProvider clock, ServiceRequestChanges requestChanges) : IRequestHandler<CancelServiceRequestCommand, RequestDto>
{
    public Task<RequestDto> Handle(CancelServiceRequestCommand r, CancellationToken ct) =>
        requestChanges.ChangeAsync(r.Id, x => x.Cancel(me.Id, clock.GetUtcNow()), respond: false, ct);
}
