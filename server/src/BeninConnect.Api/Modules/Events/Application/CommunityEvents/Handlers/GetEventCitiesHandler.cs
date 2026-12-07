using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Events.Application.Queries;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Events.Application.CommunityEvents.Handlers;

public sealed class GetEventCitiesHandler(IEventsDb db) : IRequestHandler<GetEventCitiesQuery, IReadOnlyList<string>>
{
    public async Task<IReadOnlyList<string>> Handle(GetEventCitiesQuery request, CancellationToken ct) =>
        await db.Events.AsNoTracking().Select(e => e.City).Distinct().OrderBy(c => c).ToListAsync(ct);
}
