using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Media.Contracts.Events;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Modules.Services.Application.Admin.AdminServicesSupport;
using BeninConnect.Modules.Services.Application.Commands;
using BeninConnect.Modules.Services.Domain.Enums;
using BeninConnect.Shared.Application.IntegrationEvents;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Services.Application.Admin.AdminProviders;

public sealed class DeleteProviderHandler(IServicesDb db, IEventBus bus, IAdminSession admin, ServicesNotifier servicesNotifier, ProviderRemoval providerRemoval) : IRequestHandler<DeleteProviderCommand, bool>
{
    public async Task<bool> Handle(DeleteProviderCommand request, CancellationToken ct)
    {
        var reason = ModerationReason.Require(request.Reason);
        var provider = await db.Providers.AsNoTracking().FirstOrDefaultAsync(p => p.Id == request.Id, ct) ?? throw new NotFoundException("Prestataire");
        // Clients ayant une demande en cours : prévenus avant l'effacement
        var clients = await db.Requests.Where(r => r.ProviderId == provider.Id
                && (r.Status == RequestStatus.Sent || r.Status == RequestStatus.Viewed || r.Status == RequestStatus.Accepted))
            .Select(r => r.ClientId).Distinct().ToListAsync(ct);
        var (images, files) = await providerRemoval.FilesOfAsync(provider, ct);

        // Notifications et fichiers libérés publiés AVANT : écrits dans la transaction de la suppression
        await servicesNotifier.NotifyAsync(provider.UserId, "Votre profil prestataire a été supprimé", reason, null, ct);
        foreach (var client in clients)
        {
            await servicesNotifier.NotifyAsync(client, "Demande de service annulée",
                $"Le prestataire {provider.DisplayName} n'est plus disponible sur BeninConnect.", null, ct);
        }

        if (images.Count > 0)
        {
            await bus.PublishAsync(new ImagesReleased(images), ct);
        }

        if (files.Count > 0)
        {
            await bus.PublishAsync(new AttachmentsReleased(files), ct);
        }

        await db.InTransactionAsync(() => providerRemoval.DeleteProviderAsync(provider, ct), ct);
        await admin.LogAsync("Prestataire supprimé", "ProviderProfile", provider.Id, $"{provider.DisplayName} : {reason}", ct);
        return true;
    }
}
