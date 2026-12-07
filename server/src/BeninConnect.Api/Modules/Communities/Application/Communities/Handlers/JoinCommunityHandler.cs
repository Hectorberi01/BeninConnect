using BeninConnect.Modules.Communities.Contracts;
using BeninConnect.Modules.Communities.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Communities.Application.Commands;
using BeninConnect.Modules.Communities.Application.Dtos;
using BeninConnect.Modules.Communities.Contracts.Events;
using BeninConnect.Modules.Communities.Domain.Communities;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.IntegrationEvents;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Communities.Application.Communities.Handlers;

public sealed class JoinCommunityHandler(ICommunitiesDb db, IEventBus bus, ICurrentUser me, TimeProvider clock, CommunitySupport support) : IRequestHandler<JoinCommunityCommand, MembershipDto>
{
    public async Task<MembershipDto> Handle(JoinCommunityCommand request, CancellationToken ct)
    {
        var community = await support.LoadAsync(request.CommunityId, ct);
        var before = community.StatusFor(me.Id);
        var status = community.Join(me.Id, clock.GetUtcNow());
        if (status == MembershipStatus.Member && before == MembershipStatus.None)
        {
            await bus.PublishAsync(new CommunityJoined(community.Id, community.Name, me.Id), ct);
        }

        await db.SaveChangesAsync(ct);

        return new MembershipDto(status);
    }
}
