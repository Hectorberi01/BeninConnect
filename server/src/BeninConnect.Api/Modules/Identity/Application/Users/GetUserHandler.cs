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

public sealed class GetUserHandler(IIdentityDb db, ICurrentUser me, UserViews views) : IRequestHandler<GetUserQuery, UserDto>
{
    public async Task<UserDto> Handle(GetUserQuery request, CancellationToken ct)
    {
        return await views.ForAsync(
            me.Id,
            await db.Users.AsNoTracking().FirstOrDefaultAsync(u => u.Id == request.Id, ct) ??
            throw new NotFoundException("Membre"), ct);
    }
}
