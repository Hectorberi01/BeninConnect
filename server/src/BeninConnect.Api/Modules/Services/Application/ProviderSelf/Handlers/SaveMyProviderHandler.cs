using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Services.Application;

public sealed class SaveMyProviderHandler(IServicesDb db, IEventBus bus, ICurrentUser me, TimeProvider clock, MyProviderViews providerViews, ServicesConfiguration servicesConfig) : IRequestHandler<SaveMyProviderCommand, MyProviderDto>
{
    public async Task<MyProviderDto> Handle(SaveMyProviderCommand request, CancellationToken ct)
    {
        await servicesConfig.EnsureCatalogAsync(ct);
        var now = clock.GetUtcNow();
        var profile = await db.Providers
            .FirstOrDefaultAsync(p => p.UserId == me.Id, ct);
        var oldPhoto = profile?.PhotoPath;
        if (profile is null)
        {
            profile = ProviderProfile.Create(me.Id, request.Details, request.QualificationDeclared, now);
            db.Providers.Add(profile);
        }
        else
        {
            profile.Update(request.Details, request.QualificationDeclared, now);
            // Sans incidence sur les offres : leur devise suit le pays du profil
            foreach (var offering in await db.Offerings.Where(o => o.ProviderId == profile.Id).ToListAsync(ct))
            {
                offering.Update(MyProviderViews.Details(offering), profile.Currency, offering.UpdatedAt);
            }
        }

        // Profil publié : la présentation passe le filtre de mots-clés
        var settings = await servicesConfig.SettingsAsync(ct);
        if (profile.Status == ProviderStatus.Active && profile.HiddenReason == HiddenReason.None &&
            ServiceRules.FindAlert(settings.AlertKeywords, profile.DisplayName, profile.Bio) is { } keyword)
        {
            profile.FlagAlert(keyword);
        }

        if (oldPhoto is not null && oldPhoto != profile.PhotoPath)
        {
            await bus.PublishAsync(new ImagesReleased([oldPhoto]), ct);
        }

        await db.SaveChangesAsync(ct);

        return await providerViews.DescribeAsync(profile, ct);
    }
}
