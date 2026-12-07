using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Services.Application;

/// <summary>Mise en relation : demande → conversation → acceptation → prestation terminée → avis vérifié. Aucun paiement. Outils communs aux handlers des demandes.</summary>
/// <summary>Demandes du membre connecté (client ou prestataire), 404 sinon.</summary>
public sealed class ServiceRequestStore(IServicesDb db, ICurrentUser me)
{
    public async Task<ServiceRequest> MineAsync(Guid id, CancellationToken ct) =>
        await db.Requests.FirstOrDefaultAsync(x => x.Id == id && (x.ClientId == me.Id || x.ProviderUserId == me.Id), ct)
        ?? throw new NotFoundException("Demande");
}
