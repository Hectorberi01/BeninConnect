using BeninConnect.Shared.Application;
using BeninConnect.Modules.Services.Application.Admin.AdminServicesSupport;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Modules.Services.Application.Queries;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Services.Application.Admin.AdminProviders;

public sealed class GetAdminProviderHandler(AdminProviderStore providerStore, AdminServicesReader reader) : IRequestHandler<GetAdminProviderQuery, AdminProviderDetailDto>
{
    public async Task<AdminProviderDetailDto> Handle(GetAdminProviderQuery request, CancellationToken ct) =>
        await reader.DetailAsync(await providerStore.ProviderAsync(request.Id, ct), ct);
}
