using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Communities.Contracts;
using BeninConnect.Modules.Communities.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Communities.Application.Commands;
using BeninConnect.Modules.Communities.Application.Communities;
using BeninConnect.Modules.Communities.Contracts.Events;
using BeninConnect.Shared.Application.IntegrationEvents;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Communities.Application;

public sealed class DeleteCommunityHandler(ICommunitiesDb db, IAdminSession admin, IEventBus bus) : IRequestHandler<DeleteCommunityCommand, bool>
{
    public async Task<bool> Handle(DeleteCommunityCommand request, CancellationToken ct)
    {
        var community = await db.Communities.FirstOrDefaultAsync(c => c.Id == request.Id, ct) ?? throw new NotFoundException("Communauté");
        db.Communities.Remove(community);
        await bus.PublishAsync(new CommunityDeleted(community.Id), ct);
        await db.SaveChangesAsync(ct);
        await admin.LogAsync("Communauté supprimée", "Community", community.Id, community.Name, ct);
        return true;
    }
}
