using BeninConnect.Modules.Jobs.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Jobs.Application.Abstractions;
using BeninConnect.Modules.Jobs.Application.Dtos;
using BeninConnect.Modules.Jobs.Domain.Enums;
using BeninConnect.Modules.Jobs.Domain.Offer;
using BeninConnect.Shared.Application.Common;

namespace BeninConnect.Modules.Jobs.Application.MemberJobs;

/// <summary>Rubrique Emploi des membres : offres visibles (actives, non masquées, hors doublons). Outils communs à ses handlers.</summary>
public sealed class MemberJobSupport(IJobsDb db, ICurrentUser me)
{
    public IQueryable<JobOffer> Visible => JobQueries.Visible(db.Offers);

    public async Task<HashSet<Guid>> FavoritesAsync(IEnumerable<Guid> ids, CancellationToken ct)
    {
        var list = ids.ToList();
        return list.Count == 0
            ? []
            : (await db.Favorites.AsNoTracking().Where(f => f.UserId == me.Id && list.Contains(f.OfferId)).Select(f => f.OfferId).ToListAsync(ct)).ToHashSet();
    }

    public static JobOfferSummaryDto Summary(JobOffer o, bool favorite) =>
        new(o.Id, o.Title, o.CompanyName, o.CompanyLogoUrl, o.LocationLabel, o.Country, o.Department, o.ContractType, o.ContractLabel, o.IsRemote,
            o.PublishedAt, o.Source, o.SourceLabel, o.Status, favorite);
}
