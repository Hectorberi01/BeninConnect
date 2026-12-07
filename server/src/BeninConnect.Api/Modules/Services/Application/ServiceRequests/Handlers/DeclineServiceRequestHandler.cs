using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Services.Application;

public sealed class DeclineServiceRequestHandler(ICurrentUser me, TimeProvider clock, ServiceRequestChanges requestChanges) : IRequestHandler<DeclineServiceRequestCommand, RequestDto>
{
    public Task<RequestDto> Handle(DeclineServiceRequestCommand r, CancellationToken ct) =>
        requestChanges.ChangeAsync(r.Id, x => x.Decline(me.Id, r.Reason, clock.GetUtcNow()), respond: true, ct);
}
