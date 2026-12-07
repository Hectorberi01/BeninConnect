using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Services.Application;

public sealed class ApproveProviderHandler(TimeProvider clock, ProviderDecisions providerDecisions) : IRequestHandler<ApproveProviderCommand, AdminProviderDetailDto>
{
    public Task<AdminProviderDetailDto> Handle(ApproveProviderCommand request, CancellationToken ct) =>
        providerDecisions.DecideProviderAsync(request.Id, p => p.Approve(clock.GetUtcNow()), "Profil prestataire validé", ct);
}
