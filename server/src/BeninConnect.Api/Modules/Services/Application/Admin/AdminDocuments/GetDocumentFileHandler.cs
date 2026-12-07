using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Modules.Services.Application.Queries;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Services.Application.Admin.AdminDocuments;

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
