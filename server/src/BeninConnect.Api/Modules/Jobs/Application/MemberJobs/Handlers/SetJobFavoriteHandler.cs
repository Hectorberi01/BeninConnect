using BeninConnect.Modules.Jobs.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Jobs.Application.Abstractions;
using BeninConnect.Modules.Jobs.Application.Commands;
using BeninConnect.Modules.Jobs.Application.Dtos;
using BeninConnect.Modules.Jobs.Domain.Enums;
using BeninConnect.Modules.Jobs.Domain.Offer;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Jobs.Application.MemberJobs.Handlers;

public sealed class SetJobFavoriteHandler(IJobsDb db, ICurrentUser me, TimeProvider clock) : IRequestHandler<SetJobFavoriteCommand, FavoriteDto>
{
    public async Task<FavoriteDto> Handle(SetJobFavoriteCommand r, CancellationToken ct)
    {
        var existing = await db.Favorites.FirstOrDefaultAsync(f => f.UserId == me.Id && f.OfferId == r.Id, ct);
        if (r.Favorite && existing is null)
        {
            if (!await db.Offers.AnyAsync(o => o.Id == r.Id && o.Status != JobOfferStatus.Hidden, ct))
            {
                throw new NotFoundException("Offre");
            }

            db.Favorites.Add(JobOfferFavorite.Create(me.Id, r.Id, clock.GetUtcNow()));
        }
        else if (!r.Favorite && existing is not null)
        {
            db.Favorites.Remove(existing);
        }

        await db.SaveChangesAsync(ct);
        return new FavoriteDto(r.Id, r.Favorite);
    }
}
