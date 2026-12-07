using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Identity.Application.Abstractions;
using BeninConnect.Modules.Identity.Application.Privacy;
using BeninConnect.Modules.Identity.Application.Queries;
using BeninConnect.Modules.Identity.Contracts.Dtos;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Identity.Application.Users;

public sealed class GetUsersByIdsHandler(IIdentityDb db, ICurrentUser me, UserViews views) : IRequestHandler<GetUsersByIdsQuery, IReadOnlyList<UserDto>>
{
    public async Task<IReadOnlyList<UserDto>> Handle(GetUsersByIdsQuery request, CancellationToken ct)
    {
        var ids = request.Ids
            .Distinct()
            .Take(500)
            .ToList();
        return await views.ForAsync(
            me.Id, 
            await db.Users
                .AsNoTracking()
                .Where(u => ids.Contains(u.Id)).ToListAsync(ct), ct);
    }
}
