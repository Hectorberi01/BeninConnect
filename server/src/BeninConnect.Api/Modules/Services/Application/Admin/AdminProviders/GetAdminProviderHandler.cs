using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Services.Application;

public sealed class GetAdminProviderHandler(AdminProviderStore providerStore, AdminServicesReader reader) : IRequestHandler<GetAdminProviderQuery, AdminProviderDetailDto>
{
    public async Task<AdminProviderDetailDto> Handle(GetAdminProviderQuery request, CancellationToken ct) =>
        await reader.DetailAsync(await providerStore.ProviderAsync(request.Id, ct), ct);
}
