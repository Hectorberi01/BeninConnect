using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Identity.Application.Abstractions;
using BeninConnect.Modules.Identity.Application.Commands;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Identity.Application.Blocks;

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
