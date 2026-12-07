using BeninConnect.Modules.Communities.Contracts;
using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Events.Application.CommunityEvents;
using BeninConnect.Modules.Events.Application.Dtos;
using BeninConnect.Modules.Events.Application.Queries;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Events.Application.AdminEvents;

public sealed class GetAdminEventsHandler(IEventsDb db, IMemberDirectory memberDirectory, ICommunityDirectory communityDirectory, TimeProvider clock) : IRequestHandler<GetAdminEventsQuery, IReadOnlyList<AdminEventDto>>
{
    public async Task<IReadOnlyList<AdminEventDto>> Handle(GetAdminEventsQuery request, CancellationToken ct)
    {
        var now = clock.GetUtcNow();
        var events = db.Events.AsNoTracking();
        if (!request.IncludePast)
        {
            events = events.Where(e => e.EndsAt >= now);
        }

        if (Text.Like(request.Search) is { } q)
        {
            events = events.Where(e => e.Title.ToLower().Contains(q) || e.City.ToLower().Contains(q));
        }

        var list = await events.OrderBy(e => e.StartsAt)
            .Select(e => new { e.Id, e.Title, e.Category, e.City, e.StartsAt, e.OrganizerId, e.CommunityId, Participants = e.Participants.Count, e.Capacity })
            .ToListAsync(ct);
        var organizers = await memberDirectory.GetNamesAsync(list.Select(e => e.OrganizerId), ct);
        var groups = await communityDirectory.GetInfosAsync(list.Where(e => e.CommunityId != null).Select(e => e.CommunityId!.Value), ct);
        return list.Select(e => new AdminEventDto(e.Id, e.Title, e.Category, e.City, e.StartsAt, organizers.GetValueOrDefault(e.OrganizerId) ?? "—",
            e.CommunityId is { } c ? groups.GetValueOrDefault(c)?.Name : null, e.Participants, e.Capacity)).ToList();
    }
}
