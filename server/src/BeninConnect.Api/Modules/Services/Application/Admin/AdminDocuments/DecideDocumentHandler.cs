using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Modules.Services.Application.Admin.AdminServicesSupport;
using BeninConnect.Modules.Services.Application.Commands;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Modules.Services.Domain.Enums;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Services.Application.Admin.AdminDocuments;

/// <summary>Validation : identité → badge « Identité vérifiée » ; diplôme ou registre + SIRET / IFU → « Pro vérifié ».</summary>
public sealed class DecideDocumentHandler(IServicesDb db, IAdminSession admin, TimeProvider clock, AdminProviderStore providerStore, AdminServicesReader reader, ServicesNotifier servicesNotifier) : IRequestHandler<DecideDocumentCommand, AdminDocumentDto>
{
    public async Task<AdminDocumentDto> Handle(DecideDocumentCommand request, CancellationToken ct)
    {
        var document = await db.Documents.FirstOrDefaultAsync(d => d.Id == request.Id, ct) ?? throw new NotFoundException("Justificatif");
        var provider = await providerStore.ProviderAsync(document.ProviderId, ct);
        var now = clock.GetUtcNow();
        string message;
        if (request.Approve)
        {
            document.Approve(now);
            if (document.Kind == DocumentKind.Identity)
            {
                provider.Verify(VerificationLevel.Identity, now);
                message = "Votre identité est vérifiée.";
            }
            else if (provider.HasBusinessNumber)
            {
                provider.Verify(VerificationLevel.Pro, now);
                message = "Votre justificatif est validé : vous avez le badge « Pro vérifié ».";
            }
            else
            {
                message = "Votre justificatif est validé. Ajoutez votre SIRET ou votre IFU pour obtenir le badge « Pro vérifié ».";
            }
        }
        else
        {
            document.Reject(request.Reason ?? string.Empty, now);
            message = $"Votre justificatif n'a pas pu être validé : {document.ReviewNote}";
        }

        await servicesNotifier.NotifyAsync(provider.UserId, "Vérification de votre profil prestataire", message, null, ct);
        await db.SaveChangesAsync(ct);
        await admin.LogAsync(request.Approve ? "Justificatif validé" : "Justificatif refusé", "ProviderDocument", document.Id,
            $"{provider.DisplayName} — {document.Kind}{(request.Approve ? "" : $" — {document.ReviewNote}")}", ct);
        return (await reader.DocumentsAsync([document], ct))[0];
    }
}
