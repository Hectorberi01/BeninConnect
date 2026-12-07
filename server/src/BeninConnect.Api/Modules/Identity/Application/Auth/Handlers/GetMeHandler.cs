using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Identity.Application;

public sealed class GetMeHandler(IIdentityDb db, ICurrentUser me) : IRequestHandler<GetMeQuery, UserDto>
{
    public async Task<UserDto> Handle(GetMeQuery request, CancellationToken ct) =>
        (await db.Users.FindAsync([me.Id], ct) ?? throw new NotFoundException("Compte")).ToDto();
}
