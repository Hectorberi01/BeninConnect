using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Services.Application;

/// <summary>Espace prestataire : profil, offres, portfolio, justificatifs. Outils communs aux handlers.</summary>
/// <summary>Profil prestataire du membre connecté.</summary>
public sealed class MyProviderStore(IServicesDb db, ICurrentUser me)
{
    public async Task<ProviderProfile> MineAsync(CancellationToken ct) =>
        await db.Providers.FirstOrDefaultAsync(p => p.UserId == me.Id, ct)
        ?? throw new DomainException("Créez d'abord votre profil prestataire.");
}
