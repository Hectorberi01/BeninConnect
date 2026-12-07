using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Services.Application;

public sealed class RevokeVerificationHandler(ProviderDecisions providerDecisions) : IRequestHandler<RevokeVerificationCommand, AdminProviderDetailDto>
{
    public Task<AdminProviderDetailDto> Handle(RevokeVerificationCommand request, CancellationToken ct) =>
        providerDecisions.DecideProviderAsync(request.Id, p => p.RevokeVerification(), "Vérification du prestataire retirée", ct);
}
