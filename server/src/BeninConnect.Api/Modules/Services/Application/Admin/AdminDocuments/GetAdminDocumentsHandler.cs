using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Modules.Services.Application.Admin.AdminServicesSupport;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Modules.Services.Application.Queries;
using BeninConnect.Modules.Services.Domain.Enums;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Services.Application.Admin.AdminDocuments;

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
