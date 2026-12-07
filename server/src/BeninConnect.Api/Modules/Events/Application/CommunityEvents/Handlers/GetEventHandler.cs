using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Events.Application.Dtos;
using BeninConnect.Modules.Events.Application.Queries;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Events.Application.CommunityEvents.Handlers;

public sealed class GetEventHandler(IEventsDb db) : IRequestHandler<GetEventQuery, EventDto>
{
    public async Task<EventDto> Handle(GetEventQuery request, CancellationToken ct) =>
        (await db.Events.AsNoTracking().Include(e => e.Participants).FirstOrDefaultAsync(e => e.Id == request.Id, ct)
         ?? throw new NotFoundException("Événement")).ToDto();
}
