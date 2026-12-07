using BeninConnect.Shared.Application;
using BeninConnect.Modules.Services.Application.Admin.AdminServicesSupport;
using BeninConnect.Modules.Services.Application.Commands;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Services.Application.Admin.AdminProviders;

public sealed class RejectProviderHandler(ProviderDecisions providerDecisions) : IRequestHandler<RejectProviderCommand, AdminProviderDetailDto>
{
    public Task<AdminProviderDetailDto> Handle(RejectProviderCommand request, CancellationToken ct) =>
        providerDecisions.DecideProviderAsync(request.Id, p => p.Reject(request.Reason), $"Profil prestataire refusé : {request.Reason}", ct);
}
