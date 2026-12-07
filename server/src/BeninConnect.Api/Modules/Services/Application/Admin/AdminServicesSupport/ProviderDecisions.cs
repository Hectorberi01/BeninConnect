using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Services.Domain;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Modules.Services.Domain.Enums;

namespace BeninConnect.Modules.Services.Application.Admin.AdminServicesSupport;

/// <summary>Décision de la console sur un prestataire : signalements clos, journal d'audit, notification, fiche à jour.</summary>
public sealed class ProviderDecisions(IServicesDb db, IAdminSession admin, AdminServicesReader reader, AdminProviderStore providerStore, ServiceReportsCloser reportsCloser)
{
    /// <summary>Décision sur un prestataire ; il est prévenu par l'événement de domaine levé (validé, refusé, suspendu).</summary>
    public async Task<AdminProviderDetailDto> DecideProviderAsync(Guid id, Action<ProviderProfile> decide, string action, CancellationToken ct)
    {
        var provider = await providerStore.ProviderAsync(id, ct);
        decide(provider);
        await reportsCloser.CloseReportsAsync(ReportTarget.Profile, provider.Id, action, ct);
        await db.SaveChangesAsync(ct);
        await admin.LogAsync(action, "ProviderProfile", provider.Id, provider.DisplayName, ct);
        return await reader.DetailAsync(provider, ct);
    }
}
