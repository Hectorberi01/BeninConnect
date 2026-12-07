using BeninConnect.Modules.Messaging.Contracts;
using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Modules.Services.Application.Commands;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Modules.Services.Domain.Enums;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Services.Application.ServiceRequests.Handlers;

public sealed class CreateServiceRequestHandler(IServicesDb db, IMessagingModule messaging, ICurrentUser me, TimeProvider clock, ServiceRequestViews requestViews, ServicesConfiguration servicesConfig) : IRequestHandler<CreateServiceRequestCommand, RequestDto>
{
    public async Task<RequestDto> Handle(CreateServiceRequestCommand r, CancellationToken ct)
    {
        var now = clock.GetUtcNow();
        var offering = await db.Offerings.AsNoTracking().FirstOrDefaultAsync(o => o.Id == r.OfferingId, ct) ?? throw new NotFoundException("Offre");
        var provider = await db.Providers.FirstAsync(p => p.Id == offering.ProviderId, ct);
        var request = ServiceRequest.Create(offering, provider, me.Id, r.Message, r.PreferredDate, r.City, now);

        // Anti-spam : une seule demande en cours par offre, nombre de demandes par jour
        if (await db.Requests.AnyAsync(x => x.ClientId == me.Id && x.OfferingId == offering.Id
                                            && (x.Status == RequestStatus.Sent || x.Status == RequestStatus.Viewed || x.Status == RequestStatus.Accepted), ct))
        {
            throw new ConflictException("Vous avez déjà une demande en cours pour cette offre : poursuivez la conversation.");
        }

        var settings = await servicesConfig.SettingsAsync(ct);
        if (await db.Requests.CountAsync(x => x.ClientId == me.Id && x.CreatedAt > now.AddDays(-1), ct) >= settings.DailyRequestLimit)
        {
            throw new DomainException($"Limite atteinte : {settings.DailyRequestLimit} demandes par jour. Réessayez demain.");
        }

        // Le message part dans la messagerie existante (conversation directe)
        var text = $"Demande pour « {offering.Title} »" + (r.PreferredDate is { } d ? $" (date souhaitée : {d:dd/MM/yyyy})" : "") +
                   (string.IsNullOrWhiteSpace(r.City) ? "" : $" à {request.City}") + $"\n\n{request.Message}";
        request.AttachConversation(await messaging.SendDirectAsync(me.Id, provider.UserId, text, notifyRecipient: false, ct));
        db.Requests.Add(request); // ServiceRequested : le prestataire est prévenu
        await db.SaveChangesAsync(ct);
        return (await requestViews.DescribeAsync([request], ct))[0];
    }
}
