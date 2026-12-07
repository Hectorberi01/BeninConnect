using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Events.Application.Dtos;
using BeninConnect.Modules.Events.Application.Queries;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Events.Application.CommunityEvents.Handlers;

public sealed class GetCommunityEventsHandler(EventSupport support) : IRequestHandler<GetCommunityEventsQuery, IReadOnlyList<EventDto>>
{
    public async Task<IReadOnlyList<EventDto>> Handle(GetCommunityEventsQuery request, CancellationToken ct) =>
        (await support.Upcoming.Where(e => e.CommunityId == request.CommunityId).OrderBy(e => e.StartsAt).ToListAsync(ct))
        .Select(e => e.ToDto()).ToList();
}
