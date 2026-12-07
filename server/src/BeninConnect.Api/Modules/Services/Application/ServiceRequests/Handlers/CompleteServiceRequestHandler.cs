using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Services.Application;

public sealed class CompleteServiceRequestHandler(ICurrentUser me, TimeProvider clock, ServiceRequestChanges requestChanges) : IRequestHandler<CompleteServiceRequestCommand, RequestDto>
{
    public Task<RequestDto> Handle(CompleteServiceRequestCommand r, CancellationToken ct) =>
        requestChanges.ChangeAsync(r.Id, x => x.Complete(me.Id, clock.GetUtcNow()), respond: false, ct);
}
