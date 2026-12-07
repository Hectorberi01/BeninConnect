using BeninConnect.Modules.Communities.Contracts;
using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Events.Application.CommunityEvents;
using BeninConnect.Modules.Events.Application.Dtos;
using BeninConnect.Modules.Events.Application.Queries;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Events.Application;

public sealed class GetSharedEventHandler(IEventsDb db, ICommunityDirectory communityDirectory, IMediaModule media) : IRequestHandler<GetSharedEventQuery, SharedEventDto?>
{
    public async Task<SharedEventDto?> Handle(GetSharedEventQuery request, CancellationToken ct)
    {
        var ev = await db.Events.AsNoTracking().Where(x => x.Id == request.Id)
            .Select(x => new { x.Id, x.Title, x.Category, x.Description, x.City, x.Country, x.StartsAt, x.ImagePath, x.CommunityId, Participants = x.Participants.Count })
            .FirstOrDefaultAsync(ct);
        if (ev is null)
        {
            return null;
        }

        var community = ev.CommunityId is { } cid ? (await communityDirectory.GetInfosAsync([cid], ct)).GetValueOrDefault(cid) : null;
        if (community?.IsPrivate == true)
        {
            return null;
        }

        return new SharedEventDto(ev.Id, ev.Title, ev.Category, ev.Description, ev.City, ev.Country, ev.StartsAt, media.ImageUrl(ev.ImagePath), ev.Participants,
            community?.Name);
    }
}
