using BeninConnect.Modules.Jobs.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Jobs.Application.Abstractions;
using BeninConnect.Modules.Jobs.Application.Dtos;
using BeninConnect.Modules.Jobs.Application.Queries;
using BeninConnect.Modules.Jobs.Domain.Enums;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Jobs.Application.MemberJobs.Handlers;

public sealed class GetFavoriteJobsHandler(IJobsDb db, ICurrentUser me) : IRequestHandler<GetFavoriteJobsQuery, IReadOnlyList<JobOfferSummaryDto>>
{
    public async Task<IReadOnlyList<JobOfferSummaryDto>> Handle(GetFavoriteJobsQuery r, CancellationToken ct)
    {
        var offers = await db.Favorites.AsNoTracking().Where(f => f.UserId == me.Id)
            .Join(db.Offers.AsNoTracking().Where(o => o.Status != JobOfferStatus.Hidden), f => f.OfferId, o => o.Id, (f, o) => new { f.CreatedAt, Offer = o })
            .OrderByDescending(x => x.CreatedAt).Take(200).Select(x => x.Offer).ToListAsync(ct);
        return offers.Select(o => MemberJobSupport.Summary(o, true)).ToList();
    }
}
