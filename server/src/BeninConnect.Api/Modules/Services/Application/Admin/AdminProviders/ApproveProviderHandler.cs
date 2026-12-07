using BeninConnect.Shared.Application;
using BeninConnect.Modules.Services.Application.Admin.AdminServicesSupport;
using BeninConnect.Modules.Services.Application.Commands;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Services.Application.Admin.AdminProviders;

public sealed class ApproveProviderHandler(TimeProvider clock, ProviderDecisions providerDecisions) : IRequestHandler<ApproveProviderCommand, AdminProviderDetailDto>
{
    public Task<AdminProviderDetailDto> Handle(ApproveProviderCommand request, CancellationToken ct) =>
        providerDecisions.DecideProviderAsync(request.Id, p => p.Approve(clock.GetUtcNow()), "Profil prestataire validé", ct);
}
