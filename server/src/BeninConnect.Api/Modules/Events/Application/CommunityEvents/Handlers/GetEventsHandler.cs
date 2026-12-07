using BeninConnect.Modules.Events.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Events.Application.Dtos;
using BeninConnect.Modules.Events.Application.Queries;
using BeninConnect.Modules.Events.Domain.CommunityEvents;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Events.Application.CommunityEvents.Handlers;

public sealed class GetEventsHandler(TimeProvider clock, EventSupport support) : IRequestHandler<GetEventsQuery, IReadOnlyList<EventDto>>
{
    public async Task<IReadOnlyList<EventDto>> Handle(GetEventsQuery request, CancellationToken ct)
    {
        var query = support.Upcoming;
        if (!string.IsNullOrWhiteSpace(request.Search))
        {
            var q = request.Search.Trim().ToLower();
            query = query.Where(e => e.Title.ToLower().Contains(q) || e.Description.ToLower().Contains(q) || e.City.ToLower().Contains(q));
        }

        if (!string.IsNullOrWhiteSpace(request.Category))
        {
            query = query.Where(e => e.Category == request.Category);
        }

        if (!string.IsNullOrWhiteSpace(request.City))
        {
            query = query.Where(e => e.City == request.City);
        }

        var today = new DateTimeOffset(clock.GetUtcNow().UtcDateTime.Date, TimeSpan.Zero);
        var endOfWeek = today.AddDays(7);
        var endOfMonth = today.AddDays(31);
        query = request.Period switch
        {
            EventPeriod.ThisWeek => query.Where(e => e.StartsAt < endOfWeek),
            EventPeriod.ThisMonth => query.Where(e => e.StartsAt < endOfMonth),
            EventPeriod.Later => query.Where(e => e.StartsAt >= endOfMonth),
            _ => query
        };

        return (await query.OrderBy(e => e.StartsAt).ToListAsync(ct)).Select(e => e.ToDto()).ToList();
    }
}
