using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Identity.Contracts.Events;
using BeninConnect.Modules.Media.Contracts.Events;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Shared.Application.IntegrationEvents;

namespace BeninConnect.Modules.Services.Application.Background;

/// <summary>Compte supprimé : profil prestataire, offres, justificatifs, favoris et signalements effacés ; ses avis retirés.</summary>
public sealed class DeleteMemberServices(IServicesDb db, IEventBus bus, ProviderRemoval providerRemoval, ProviderStats providerStats) : IIntegrationEventHandler<MemberDeleted>
{
    public async Task Handle(MemberDeleted e, CancellationToken ct)
    {
        var images = new List<string>();
        var files = new List<string>();
        if (await db.Providers.AsNoTracking().FirstOrDefaultAsync(p => p.UserId == e.UserId, ct) is { } profile)
        {
            (images, files) = await providerRemoval.FilesOfAsync(profile, ct);
            await providerRemoval.DeleteProviderAsync(profile, ct);
        }

        var rated = await db.Reviews.Where(r => r.AuthorId == e.UserId).Select(r => r.ProviderId).Distinct().ToListAsync(ct);
        await db.Reviews.Where(r => r.AuthorId == e.UserId).ExecuteDeleteAsync(ct);
        await db.Requests.Where(r => r.ClientId == e.UserId).ExecuteDeleteAsync(ct);
        await db.Favorites.Where(f => f.UserId == e.UserId).ExecuteDeleteAsync(ct);
        await db.Reports.Where(r => r.AuthorId == e.UserId).ExecuteDeleteAsync(ct);
        foreach (var providerId in rated)
        {
            await providerStats.RefreshRatingAsync(providerId, ct);
        }

        if (images.Count > 0)
        {
            await bus.PublishAsync(new ImagesReleased(images), ct);
        }

        if (files.Count > 0)
        {
            await bus.PublishAsync(new AttachmentsReleased(files), ct);
        }

        await db.SaveChangesAsync(ct);
    }
}
