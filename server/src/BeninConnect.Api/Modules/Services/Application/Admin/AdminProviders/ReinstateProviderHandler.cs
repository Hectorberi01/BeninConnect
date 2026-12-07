using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Services.Application;

public sealed class ReinstateProviderHandler(ProviderDecisions providerDecisions) : IRequestHandler<ReinstateProviderCommand, AdminProviderDetailDto>
{
    public Task<AdminProviderDetailDto> Handle(ReinstateProviderCommand request, CancellationToken ct) =>
        providerDecisions.DecideProviderAsync(request.Id, p => p.Reinstate(), "Prestataire rétabli", ct);
}
