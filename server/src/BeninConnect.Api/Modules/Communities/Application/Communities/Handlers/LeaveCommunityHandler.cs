using BeninConnect.Modules.Communities.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Communities.Application.Commands;
using BeninConnect.Modules.Communities.Application.Dtos;
using BeninConnect.Modules.Communities.Domain.Communities;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Communities.Application.Communities.Handlers;

public sealed class LeaveCommunityHandler(ICommunitiesDb db, ICurrentUser me, CommunitySupport support) : IRequestHandler<LeaveCommunityCommand, MembershipDto>
{
    public async Task<MembershipDto> Handle(LeaveCommunityCommand request, CancellationToken ct)
    {
        var community = await support.LoadAsync(request.CommunityId, ct);
        community.Leave(me.Id);
        await db.SaveChangesAsync(ct);
        return new MembershipDto(MembershipStatus.None);
    }
}
