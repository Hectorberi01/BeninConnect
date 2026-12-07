using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Media.Contracts.Events;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Modules.Services.Application.Commands;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.IntegrationEvents;
using BeninConnect.Shared.Application.Mediator;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Services.Application.ProviderSelf.Handlers;

/// <summary>Offre déjà demandée : désactivée plutôt que supprimée (historique des demandes et des avis).</summary>
public sealed class DeleteOfferingHandler(IServicesDb db, IEventBus bus, MyProviderStore providerStore) : IRequestHandler<DeleteOfferingCommand, CountDto>
{
    public async Task<CountDto> Handle(DeleteOfferingCommand request, CancellationToken ct)
    {
        var profile = await providerStore.MineAsync(ct);
        var offering = await db.Offerings.FirstOrDefaultAsync(o => o.Id == request.Id && o.ProviderId == profile.Id, ct) ?? throw new NotFoundException("Offre");
        if (await db.Requests.AnyAsync(r => r.OfferingId == offering.Id, ct))
        {
            throw new DomainException("Cette offre a déjà reçu des demandes : désactivez-la plutôt que de la supprimer.");
        }

        db.Offerings.Remove(offering);
        if (offering.Images.Count > 0)
        {
            await bus.PublishAsync(new ImagesReleased(offering.Images), ct);
        }

        await db.SaveChangesAsync(ct);

        return new CountDto(1);
    }
}
