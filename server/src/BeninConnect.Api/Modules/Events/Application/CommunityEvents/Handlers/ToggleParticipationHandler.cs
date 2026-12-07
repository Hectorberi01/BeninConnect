using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Events.Application;

public sealed class ToggleParticipationHandler(IEventsDb db, ICurrentUser me, TimeProvider clock) : IRequestHandler<ToggleParticipationCommand, ParticipationDto>
{
    public async Task<ParticipationDto> Handle(ToggleParticipationCommand request, CancellationToken ct)
    {
        var ev = await db.Events.Include(e => e.Participants).FirstOrDefaultAsync(e => e.Id == request.EventId, ct)
                 ?? throw new NotFoundException("Événement");
        var participating = ev.ToggleParticipation(me.Id, clock.GetUtcNow());
        await db.SaveChangesAsync(ct);
        return new ParticipationDto(participating, ev.ToDto());
    }
}
