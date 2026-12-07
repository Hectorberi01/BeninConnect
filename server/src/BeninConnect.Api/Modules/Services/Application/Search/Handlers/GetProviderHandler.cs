using BeninConnect.Modules.Identity.Contracts;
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

public sealed class GetProviderHandler(IServicesDb db, IMemberRelations memberRelations, ICurrentUser me, ServiceCatalogQueries support) : IRequestHandler<GetProviderQuery, ProviderDetailDto>
{
    public async Task<ProviderDetailDto> Handle(GetProviderQuery request, CancellationToken ct)
    {
        var p = await db.Providers.AsNoTracking().FirstOrDefaultAsync(x => x.Id == request.Id, ct) ?? throw new NotFoundException("Prestataire");
        var mine = p.UserId == me.Id;
        if (!mine && (!p.IsSearchable || (await memberRelations.GetBlockedRelationsAsync(me.Id, ct)).Contains(p.UserId)))
        {
            throw new NotFoundException("Prestataire");
        }

        var offerings = await db.Offerings.AsNoTracking().Where(o => o.ProviderId == p.Id && o.IsActive && o.HiddenReason == HiddenReason.None)
            .OrderBy(o => o.CreatedAt).ToListAsync(ct);
        var ids = offerings.Select(o => o.CategoryId).Distinct().ToList();
        var categories = await db.Categories.AsNoTracking().Where(c => ids.Contains(c.Id)).ToDictionaryAsync(c => c.Id, ct);

        // Téléphone : public, ou après acceptation d'une demande de ce membre
        var revealed = p.Phone is not null && (p.PhoneIsPublic || mine || await db.Requests.AnyAsync(x =>
            x.ProviderId == p.Id && x.ClientId == me.Id && (x.Status == RequestStatus.Accepted || x.Status == RequestStatus.Completed), ct));
        var favorite = await db.Favorites.AnyAsync(f => f.UserId == me.Id && f.ProviderId == p.Id, ct);
        return new ProviderDetailDto(p.Id, p.UserId, p.DisplayName, p.Bio, p.PhotoPath, p.City, p.Country, p.ServiceRadiusKm, p.ServesAtHome,
            p.HasPremises, p.LegalStatus, p.VerificationLevel, p.RatingAverage, p.RatingCount, p.ResponseRate, p.MedianResponseMinutes,
            p.ContactPreference, revealed ? p.Phone : null, p.ApprovedAt, favorite, mine, categories.Values.Any(c => c.RequiresQualification),
            offerings.Select(o => o.ToDto(categories)).ToList(), await support.ReviewsAsync(p.Id, 0, 10, ct));
    }
}
