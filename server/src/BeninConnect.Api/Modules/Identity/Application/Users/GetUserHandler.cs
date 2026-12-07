using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Identity.Application;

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
