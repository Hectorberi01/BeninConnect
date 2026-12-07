using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Shared.Application.Common;

namespace BeninConnect.Modules.Services.Application.ServiceRequests;

/// <summary>Demandes du membre connecté (client ou prestataire), 404 sinon.</summary>
public sealed class ServiceRequestStore(IServicesDb db, ICurrentUser me)
{
    public async Task<ServiceRequest> MineAsync(Guid id, CancellationToken ct) =>
        await db.Requests.FirstOrDefaultAsync(x => x.Id == id && (x.ClientId == me.Id || x.ProviderUserId == me.Id), ct)
        ?? throw new NotFoundException("Demande");
}
