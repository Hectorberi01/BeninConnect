using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Jobs.Application.Abstractions;
using BeninConnect.Modules.Jobs.Application.Dtos;
using BeninConnect.Modules.Jobs.Application.Queries;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Jobs.Application.MemberJobs.Handlers;

public sealed class GetJobOfferHandler(IJobsDb db, ICurrentUser me) : IRequestHandler<GetJobOfferQuery, JobOfferDto>
{
    public async Task<JobOfferDto> Handle(GetJobOfferQuery r, CancellationToken ct)
    {
        var offer = await JobQueries.FindReadableAsync(db.Offers, r.Id, ct);
        var favorite = await db.Favorites.AnyAsync(f => f.UserId == me.Id && f.OfferId == offer.Id, ct);
        var reported = await db.Reports.AnyAsync(x => x.UserId == me.Id && x.OfferId == offer.Id, ct);
        return JobQueries.Detail(offer, favorite, reported);
    }
}
