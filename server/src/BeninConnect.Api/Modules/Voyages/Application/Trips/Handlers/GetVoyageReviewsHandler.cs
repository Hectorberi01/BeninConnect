using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Voyages.Application.Abstractions;
using BeninConnect.Modules.Voyages.Application.Queries;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Voyages.Application.Trips.Handlers;

public sealed class GetVoyageReviewsHandler(IVoyagesDb db, IMemberRelations memberRelations, IMemberDirectory memberDirectory, ICurrentUser me) : IRequestHandler<GetVoyageReviewsQuery, VoyageReviewPageDto>
{
    public async Task<VoyageReviewPageDto> Handle(GetVoyageReviewsQuery q, CancellationToken ct)
    {
        var blocked = await memberRelations.GetBlockedRelationsAsync(me.Id, ct);
        if (blocked.Contains(q.UserId))
        {
            throw new NotFoundException("Membre");
        }

        var reviews = (await db.Reviews.AsNoTracking().Where(r => r.TargetId == q.UserId && !r.IsHidden)
            .OrderByDescending(r => r.CreatedAt).Take(50).ToListAsync(ct)).Where(r => !blocked.Contains(r.AuthorId)).ToList();
        var people = await VoyagesFormat.PeopleAsync(memberDirectory, reviews.Select(r => r.AuthorId), ct);
        var aboutTraveler = reviews.Where(r => r.AboutTraveler).ToList();
        return new VoyageReviewPageDto(
            reviews.Select(r => new VoyageReviewDto(r.Id, VoyagesFormat.Person(people, r.AuthorId), r.Rating, r.Comment, r.CreatedAt, r.AboutTraveler)).ToList(),
            aboutTraveler.Count == 0 ? 0 : Math.Round(aboutTraveler.Average(r => r.Rating), 1), aboutTraveler.Count);
    }
}
