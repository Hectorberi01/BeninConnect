using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Events.Application;

public sealed class GetCommunityEventsHandler(EventSupport support) : IRequestHandler<GetCommunityEventsQuery, IReadOnlyList<EventDto>>
{
    public async Task<IReadOnlyList<EventDto>> Handle(GetCommunityEventsQuery request, CancellationToken ct) =>
        (await support.Upcoming.Where(e => e.CommunityId == request.CommunityId).OrderBy(e => e.StartsAt).ToListAsync(ct))
        .Select(e => e.ToDto()).ToList();
}
