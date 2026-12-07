using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Media.Contracts.Events;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Modules.Services.Application.Commands;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.IntegrationEvents;
using BeninConnect.Shared.Application.Mediator;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Services.Application.ProviderSelf.Handlers;

public sealed class SaveOfferingHandler(IServicesDb db, IEventBus bus, TimeProvider clock, MyProviderStore providerStore, ServicesConfiguration servicesConfig) : IRequestHandler<SaveOfferingCommand, OfferingDto>
{
    public async Task<OfferingDto> Handle(SaveOfferingCommand request, CancellationToken ct)
    {
        var profile = await providerStore.MineAsync(ct);
        profile.EnsureNotSuspended();

        var category = await db.Categories.AsNoTracking().FirstOrDefaultAsync(c => c.Id == request.Details.CategoryId && c.IsActive, ct)
                       ?? throw new DomainException("Choisissez une catégorie.");
        if (await db.Categories.AnyAsync(c => c.ParentId == category.Id, ct))
        {
            throw new DomainException($"Choisissez une sous-catégorie de « {category.Name} ».");
        }

        foreach (var image in request.Details.Images)
        {
            if (Rules.ImagePath("Images", image).Any())
            {
                throw new DomainException("Photo invalide.");
            }
        }

        var now = clock.GetUtcNow();
        ServiceOffering offering;
        var released = new List<string>();
        if (request.Id is { } id)
        {
            offering = await db.Offerings.FirstOrDefaultAsync(o => o.Id == id && o.ProviderId == profile.Id, ct) ?? throw new NotFoundException("Offre");
            released.AddRange(offering.Images.Except(request.Details.Images));
            offering.Update(request.Details, profile.Currency, now);
            offering.ClearAlert();
        }
        else
        {
            if (await db.Offerings.CountAsync(o => o.ProviderId == profile.Id, ct) >= 30)
            {
                throw new DomainException("30 offres au plus par prestataire.");
            }

            offering = ServiceOffering.Create(profile.Id, request.Details, profile.Currency, now);
            db.Offerings.Add(offering);
        }

        // Publiée directement, sauf mot-clé d'alerte : masquée et placée dans la file de la console
        var settings = await servicesConfig.SettingsAsync(ct);
        if (!offering.IsHidden && ServiceRules.FindAlert(settings.AlertKeywords, offering.Title, offering.Description) is { } keyword)
        {
            offering.FlagAlert(keyword);
        }

        if (released.Count > 0)
        {
            await bus.PublishAsync(new ImagesReleased(released), ct);
        }

        await db.SaveChangesAsync(ct);

        return offering.ToDto(new Dictionary<Guid, ServiceCategory> { [category.Id] = category });
    }
}
