using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Editorial.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Editorial.Application.Abstractions;
using BeninConnect.Modules.Editorial.Application.Commands;
using BeninConnect.Modules.Editorial.Application.Dtos;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Editorial.Application.AdminEditorial.Handlers;

public sealed class UpdateSourceHandler(IEditorialDb db, IAdminSession admin) : IRequestHandler<UpdateSourceCommand, SourceDto>
{
    public async Task<SourceDto> Handle(UpdateSourceCommand request, CancellationToken ct)
    {
        var source = await db.Sources.FirstOrDefaultAsync(s => s.Id == request.Id, ct) ?? throw new NotFoundException("Source");
        source.Update(request.Name, request.Url, request.IsEnabled);
        await db.SaveChangesAsync(ct);
        await admin.LogAsync("Source éditoriale modifiée", "EditorialSource", source.Id, $"{source.Name} — {(source.IsEnabled ? "active" : "en pause")}", ct);
        return EditorialMapping.ToDto(source);
    }
}
