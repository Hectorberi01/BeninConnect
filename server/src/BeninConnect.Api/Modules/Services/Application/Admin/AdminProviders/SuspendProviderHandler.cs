using BeninConnect.Shared.Application;
using BeninConnect.Modules.Services.Application.Admin.AdminServicesSupport;
using BeninConnect.Modules.Services.Application.Commands;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Services.Application.Admin.AdminProviders;

public sealed class SuspendProviderHandler(ProviderDecisions providerDecisions) : IRequestHandler<SuspendProviderCommand, AdminProviderDetailDto>
{
    public Task<AdminProviderDetailDto> Handle(SuspendProviderCommand request, CancellationToken ct) =>
        providerDecisions.DecideProviderAsync(request.Id, p => p.Suspend(request.Reason), $"Prestataire suspendu : {request.Reason}", ct);
}
