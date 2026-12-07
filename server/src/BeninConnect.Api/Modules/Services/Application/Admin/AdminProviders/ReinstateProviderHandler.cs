using BeninConnect.Shared.Application;
using BeninConnect.Modules.Services.Application.Admin.AdminServicesSupport;
using BeninConnect.Modules.Services.Application.Commands;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Services.Application.Admin.AdminProviders;

public sealed class ReinstateProviderHandler(ProviderDecisions providerDecisions) : IRequestHandler<ReinstateProviderCommand, AdminProviderDetailDto>
{
    public Task<AdminProviderDetailDto> Handle(ReinstateProviderCommand request, CancellationToken ct) =>
        providerDecisions.DecideProviderAsync(request.Id, p => p.Reinstate(), "Prestataire rétabli", ct);
}
