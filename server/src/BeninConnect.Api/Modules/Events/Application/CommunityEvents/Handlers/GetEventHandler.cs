using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Events.Application;

public sealed class GetEventHandler(IEventsDb db) : IRequestHandler<GetEventQuery, EventDto>
{
    public async Task<EventDto> Handle(GetEventQuery request, CancellationToken ct) =>
        (await db.Events.AsNoTracking().Include(e => e.Participants).FirstOrDefaultAsync(e => e.Id == request.Id, ct)
         ?? throw new NotFoundException("Événement")).ToDto();
}
