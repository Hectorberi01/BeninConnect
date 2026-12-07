using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Communities.Application.Commands;
using BeninConnect.Modules.Communities.Application.Dtos;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Communities.Application.Communities.Handlers;

public sealed class CancelJoinRequestHandler(ICommunitiesDb db, ICurrentUser me, CommunitySupport support) : IRequestHandler<CancelJoinRequestCommand, MembershipDto>
{
    public async Task<MembershipDto> Handle(CancelJoinRequestCommand request, CancellationToken ct)
    {
        var community = await support.LoadAsync(request.CommunityId, ct);
        community.CancelJoinRequest(me.Id);
        await db.SaveChangesAsync(ct);
        return new MembershipDto(community.StatusFor(me.Id));
    }
}
