using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Services.Application;

public sealed class SuspendProviderHandler(ProviderDecisions providerDecisions) : IRequestHandler<SuspendProviderCommand, AdminProviderDetailDto>
{
    public Task<AdminProviderDetailDto> Handle(SuspendProviderCommand request, CancellationToken ct) =>
        providerDecisions.DecideProviderAsync(request.Id, p => p.Suspend(request.Reason), $"Prestataire suspendu : {request.Reason}", ct);
}
