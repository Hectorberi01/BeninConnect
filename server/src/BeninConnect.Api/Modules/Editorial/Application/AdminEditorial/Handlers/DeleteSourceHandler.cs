using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Editorial.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Editorial.Application.Abstractions;
using BeninConnect.Modules.Editorial.Application.Commands;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Editorial.Application.AdminEditorial.Handlers;

/// <summary>Les contenus déjà collectés restent (historique, dédoublonnage).</summary>
public sealed class DeleteSourceHandler(IEditorialDb db, IAdminSession admin) : IRequestHandler<DeleteSourceCommand, CountDto>
{
    public async Task<CountDto> Handle(DeleteSourceCommand request, CancellationToken ct)
    {
        var source = await db.Sources.FirstOrDefaultAsync(s => s.Id == request.Id, ct) ?? throw new NotFoundException("Source");
        db.Sources.Remove(source);
        await db.SaveChangesAsync(ct);
        await admin.LogAsync("Source éditoriale supprimée", "EditorialSource", source.Id, source.Name, ct);
        return new CountDto(1);
    }
}
