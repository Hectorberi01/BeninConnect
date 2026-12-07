using BeninConnect.Modules.Services.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Modules.Services.Application.Dtos;

namespace BeninConnect.Modules.Services.Application.ServiceRequests;

/// <summary>Transition d'une demande : enregistrement, statistiques de réponse du prestataire, notification.</summary>
public sealed class ServiceRequestChanges(IServicesDb db, ServiceRequestStore requestStore, ServiceRequestViews requestViews, ProviderStats providerStats)
{
    /// <summary>Change l'état de la demande ; l'autre partie est prévenue par l'événement de domaine levé.</summary>
    public async Task<RequestDto> ChangeAsync(Guid id, Action<ServiceRequest> change, bool respond, CancellationToken ct)
    {
        var request = await requestStore.MineAsync(id, ct);
        change(request);
        await db.SaveChangesAsync(ct);
        if (respond)
        {
            var provider = await db.Providers.FirstAsync(p => p.Id == request.ProviderId, ct);
            await providerStats.RefreshResponseStatsAsync(provider, ct);
            await db.SaveChangesAsync(ct);
        }

        return (await requestViews.DescribeAsync([request], ct))[0];
    }
}
