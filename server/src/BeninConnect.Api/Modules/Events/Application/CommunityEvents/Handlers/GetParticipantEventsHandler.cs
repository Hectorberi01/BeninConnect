using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Events.Application.Dtos;
using BeninConnect.Modules.Events.Application.Queries;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Events.Application.CommunityEvents.Handlers;

public sealed class GetParticipantEventsHandler(EventSupport support) : IRequestHandler<GetParticipantEventsQuery, IReadOnlyList<EventDto>>
{
    public async Task<IReadOnlyList<EventDto>> Handle(GetParticipantEventsQuery request, CancellationToken ct) =>
        (await support.Upcoming.Where(e => e.Participants.Any(p => p.UserId == request.UserId)).OrderBy(e => e.StartsAt).ToListAsync(ct))
        .Select(e => e.ToDto()).ToList();
}
