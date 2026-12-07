using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Services.Application.ProviderSelf;

/// <summary>Profil prestataire du membre connecté.</summary>
public sealed class MyProviderStore(IServicesDb db, ICurrentUser me)
{
    public async Task<ProviderProfile> MineAsync(CancellationToken ct) =>
        await db.Providers.FirstOrDefaultAsync(p => p.UserId == me.Id, ct)
        ?? throw new DomainException("Créez d'abord votre profil prestataire.");
}
