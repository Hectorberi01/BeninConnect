using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Modules.Services.Application.Queries;
using BeninConnect.Modules.Services.Domain.Enums;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Services.Application.Search.Handlers;

public sealed class GetFavoriteProvidersHandler(IServicesDb db, ICurrentUser me, ServiceCatalogQueries support) : IRequestHandler<GetFavoriteProvidersQuery, IReadOnlyList<ProviderCardDto>>
{
    public async Task<IReadOnlyList<ProviderCardDto>> Handle(GetFavoriteProvidersQuery request, CancellationToken ct)
    {
        var ids = await db.Favorites.AsNoTracking().Where(f => f.UserId == me.Id).OrderByDescending(f => f.CreatedAt).Select(f => f.ProviderId)
            .Take(200).ToListAsync(ct);
        var providers = (await db.Providers.AsNoTracking().Where(p => ids.Contains(p.Id) && p.Status == ProviderStatus.Active && p.HiddenReason == HiddenReason.None)
            .ToListAsync(ct)).OrderBy(p => ids.IndexOf(p.Id)).ToList();
        var offerings = db.Offerings.AsNoTracking().Where(o => o.IsActive && o.HiddenReason == HiddenReason.None);
        return await support.CardsAsync(providers.Select(p => (p, (double?)null)).ToList(), offerings, ct);
    }
}
