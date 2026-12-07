using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Events.Application;

public sealed class GetEventCitiesHandler(IEventsDb db) : IRequestHandler<GetEventCitiesQuery, IReadOnlyList<string>>
{
    public async Task<IReadOnlyList<string>> Handle(GetEventCitiesQuery request, CancellationToken ct) =>
        await db.Events.AsNoTracking().Select(e => e.City).Distinct().OrderBy(c => c).ToListAsync(ct);
}
