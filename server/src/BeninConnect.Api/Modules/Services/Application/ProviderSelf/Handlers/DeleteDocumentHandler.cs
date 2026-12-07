using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Services.Application;

public sealed class DeleteDocumentHandler(IServicesDb db, IEventBus bus, MyProviderStore providerStore) : IRequestHandler<DeleteDocumentCommand, CountDto>
{
    public async Task<CountDto> Handle(DeleteDocumentCommand request, CancellationToken ct)
    {
        var profile = await providerStore.MineAsync(ct);
        var document = await db.Documents.FirstOrDefaultAsync(d => d.Id == request.Id && d.ProviderId == profile.Id, ct)
                       ?? throw new NotFoundException("Justificatif");
        document.EnsureDeletable();

        db.Documents.Remove(document);
        await bus.PublishAsync(new AttachmentsReleased([document.FileName]), ct);
        await db.SaveChangesAsync(ct);
        return new CountDto(1);
    }
}
