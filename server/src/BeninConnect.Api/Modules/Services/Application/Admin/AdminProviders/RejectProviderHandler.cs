using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Services.Application;

public sealed class RejectProviderHandler(ProviderDecisions providerDecisions) : IRequestHandler<RejectProviderCommand, AdminProviderDetailDto>
{
    public Task<AdminProviderDetailDto> Handle(RejectProviderCommand request, CancellationToken ct) =>
        providerDecisions.DecideProviderAsync(request.Id, p => p.Reject(request.Reason), $"Profil prestataire refusé : {request.Reason}", ct);
}
