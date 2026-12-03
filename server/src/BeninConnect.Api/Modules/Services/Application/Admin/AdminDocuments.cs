using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Services.Application;

// Console des services : justificatifs.

public sealed class GetAdminDocumentsHandler(IServicesDb db, AdminServicesReader reader) : IRequestHandler<GetAdminDocumentsQuery, PagedResult<AdminDocumentDto>>
{
    public async Task<PagedResult<AdminDocumentDto>> Handle(GetAdminDocumentsQuery request, CancellationToken ct)
    {
        var (skip, take) = Text.Page(request.Skip, request.Take);
        var query = db.Documents.AsNoTracking().Where(d => d.Status == request.Status);
        var total = await query.CountAsync(ct);
        var page = await (request.Status == DocumentStatus.Pending ? query.OrderBy(d => d.UploadedAt) : query.OrderByDescending(d => d.ReviewedAt))
            .Skip(skip).Take(take).ToListAsync(ct);
        return new PagedResult<AdminDocumentDto>(await reader.DocumentsAsync(page, ct), total, skip);
    }
}

public sealed class GetDocumentFileHandler(IServicesDb db, IMediaModule media, IAdminSession admin) : IRequestHandler<GetDocumentFileQuery, DocumentFile>
{
    public async Task<DocumentFile> Handle(GetDocumentFileQuery request, CancellationToken ct)
    {
        var document = await db.Documents.AsNoTracking().FirstOrDefaultAsync(d => d.Id == request.Id, ct) ?? throw new NotFoundException("Justificatif");
        var file = await media.OpenAttachmentAsync(document.FileName, ct) ?? throw new NotFoundException("Fichier");
        await admin.LogAsync("Justificatif consulté", "ProviderDocument", document.Id, document.OriginalName, ct);
        return new DocumentFile(file.Content, file.Length, file.ContentType, document.OriginalName);
    }
}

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

        await db.SaveChangesAsync(ct);
        await admin.LogAsync(request.Approve ? "Justificatif validé" : "Justificatif refusé", "ProviderDocument", document.Id,
            $"{provider.DisplayName} — {document.Kind}{(request.Approve ? "" : $" — {document.ReviewNote}")}", ct);
        await servicesNotifier.NotifyAsync(provider.UserId, "Vérification de votre profil prestataire", message, null, ct);
        return (await reader.DocumentsAsync([document], ct))[0];
    }
}
