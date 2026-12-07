using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Editorial.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Editorial.Application;

public sealed class AddSourceHandler(IEditorialDb db, IAdminSession admin, TimeProvider clock) : IRequestHandler<AddSourceCommand, SourceDto>
{
    public async Task<SourceDto> Handle(AddSourceCommand request, CancellationToken ct)
    {
        var source = EditorialSource.Create(request.Name, request.Url, clock.GetUtcNow());
        if (await db.Sources.AnyAsync(s => s.Url == source.Url, ct))
        {
            throw new DomainException("Cette source est déjà suivie.");
        }

        db.Sources.Add(source);
        await db.SaveChangesAsync(ct);
        await admin.LogAsync("Source éditoriale ajoutée", "EditorialSource", source.Id, $"{source.Name} — {source.Url}", ct);
        return EditorialMapping.ToDto(source);
    }
}
