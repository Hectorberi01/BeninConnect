using BeninConnect.Modules.Communities.Domain;
using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Communities.Application.Dtos;
using BeninConnect.Modules.Communities.Application.Queries;
using BeninConnect.Modules.Communities.Domain.Communities;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Communities.Application.Communities.Handlers;

public sealed class GetCommunityMembersHandler(IMemberDirectory memberDirectory, ICurrentUser me, CommunitySupport support) : IRequestHandler<GetCommunityMembersQuery, IReadOnlyList<CommunityMemberDto>>
{
    public async Task<IReadOnlyList<CommunityMemberDto>> Handle(GetCommunityMembersQuery request, CancellationToken ct)
    {
        var community = await support.Read.FirstOrDefaultAsync(c => c.Id == request.CommunityId, ct) ?? throw new NotFoundException("Communauté");
        if (community.IsPrivate && !community.IsMember(me.Id))
        {
            throw new ForbiddenException("Cette communauté est privée.");
        }

        var roles = community.Members.ToDictionary(m => m.UserId, m => m.UserId == community.OwnerId ? CommunityRole.Owner : m.Role);
        var users = await memberDirectory.GetUsersForViewerAsync(me.Id, roles.Keys, ct);
        return users.Values
            .Select(u => new CommunityMemberDto(u, roles[u.Id]))
            .OrderByDescending(m => m.Role).ThenBy(m => m.User.FirstName)
            .ToList();
    }
}
