using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Events.Application.Commands;
using BeninConnect.Modules.Events.Application.Dtos;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Events.Application.CommunityEvents.Handlers;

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
