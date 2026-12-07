using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Services.Application;

/// <summary>Décisions de modération communes : prestataire chargé, signalements clos, action journalisée.</summary>
/// <summary>Prestataire chargé pour une décision de la console.</summary>
public sealed class AdminProviderStore(IServicesDb db)
{
    public async Task<ProviderProfile> ProviderAsync(Guid id, CancellationToken ct) =>
        await db.Providers.FirstOrDefaultAsync(p => p.Id == id, ct) ?? throw new NotFoundException("Prestataire");
}
