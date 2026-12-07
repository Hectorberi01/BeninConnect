using BeninConnect.Shared.Application;
using BeninConnect.Modules.Services.Application.Admin.AdminServicesSupport;
using BeninConnect.Modules.Services.Application.Commands;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Services.Application.Admin.AdminProviders;

public sealed class RevokeVerificationHandler(ProviderDecisions providerDecisions) : IRequestHandler<RevokeVerificationCommand, AdminProviderDetailDto>
{
    public Task<AdminProviderDetailDto> Handle(RevokeVerificationCommand request, CancellationToken ct) =>
        providerDecisions.DecideProviderAsync(request.Id, p => p.RevokeVerification(), "Vérification du prestataire retirée", ct);
}
