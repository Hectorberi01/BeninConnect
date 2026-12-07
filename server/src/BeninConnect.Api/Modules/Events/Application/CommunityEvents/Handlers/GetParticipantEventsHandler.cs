using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Events.Application;

public sealed class GetParticipantEventsHandler(EventSupport support) : IRequestHandler<GetParticipantEventsQuery, IReadOnlyList<EventDto>>
{
    public async Task<IReadOnlyList<EventDto>> Handle(GetParticipantEventsQuery request, CancellationToken ct) =>
        (await support.Upcoming.Where(e => e.Participants.Any(p => p.UserId == request.UserId)).OrderBy(e => e.StartsAt).ToListAsync(ct))
        .Select(e => e.ToDto()).ToList();
}
