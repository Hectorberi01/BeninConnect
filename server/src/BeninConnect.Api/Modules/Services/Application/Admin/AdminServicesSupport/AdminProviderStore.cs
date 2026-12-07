using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Services.Application.Abstractions;

namespace BeninConnect.Modules.Services.Application.Admin.AdminServicesSupport;

/// <summary>Prestataire chargé pour une décision de la console.</summary>
public sealed class AdminProviderStore(IServicesDb db)
{
    public async Task<ProviderProfile> ProviderAsync(Guid id, CancellationToken ct) =>
        await db.Providers.FirstOrDefaultAsync(p => p.Id == id, ct) ?? throw new NotFoundException("Prestataire");
}
