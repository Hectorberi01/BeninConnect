using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Identity.Application.Abstractions;
using BeninConnect.Modules.Identity.Application.Privacy;
using BeninConnect.Modules.Identity.Application.Queries;
using BeninConnect.Modules.Identity.Contracts.Dtos;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Identity.Application.Blocks;

public sealed class GetBlockedUsersHandler(IIdentityDb db, ICurrentUser me, UserViews userViews) : IRequestHandler<GetBlockedUsersQuery, IReadOnlyList<UserDto>>
{
    public async Task<IReadOnlyList<UserDto>> Handle(GetBlockedUsersQuery request, CancellationToken ct)
    {
        var blocked = await db.Blocks
            .AsNoTracking()
            .Where(b => b.BlockerId == me.Id)
            .OrderByDescending(b => b.CreatedAt)
            .Select(b => b.BlockedId)
            .ToListAsync(ct);
        
        var users = await db.Users
            .AsNoTracking()
            .Where(u => blocked.Contains(u.Id))
            .ToDictionaryAsync(u => u.Id, ct);
        
        var views = (await userViews.ForAsync(me.Id, users.Values.ToList(), ct)).ToDictionary(u => u.Id);
        return blocked.Where(views.ContainsKey).Select(id => views[id]).ToList();
    }
}
