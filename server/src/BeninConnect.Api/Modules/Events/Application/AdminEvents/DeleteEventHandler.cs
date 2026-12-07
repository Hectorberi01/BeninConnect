using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Events.Application.Commands;
using BeninConnect.Modules.Events.Application.CommunityEvents;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Events.Application.AdminEvents;

public sealed class DeleteEventHandler(IEventsDb db, IAdminSession admin) : IRequestHandler<DeleteEventCommand, bool>
{
    public async Task<bool> Handle(DeleteEventCommand request, CancellationToken ct)
    {
        var ev = await db.Events.FirstOrDefaultAsync(e => e.Id == request.Id, ct) ?? throw new NotFoundException("Événement");
        db.Events.Remove(ev);
        await db.SaveChangesAsync(ct);
        await admin.LogAsync("Événement supprimé", "Event", ev.Id, ev.Title, ct);
        return true;
    }
}
