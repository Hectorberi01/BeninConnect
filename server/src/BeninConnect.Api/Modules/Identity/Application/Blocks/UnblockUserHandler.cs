using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Identity.Application;

public sealed class UnblockUserHandler(IIdentityDb db, ICurrentUser me) : IRequestHandler<UnblockUserCommand, bool>
{
    public async Task<bool> Handle(UnblockUserCommand request, CancellationToken ct)
    {
        await db.Blocks
            .Where(b => b.BlockerId == me.Id && b.BlockedId == request.UserId)
            .ExecuteDeleteAsync(ct);
        return true;
    }
}
