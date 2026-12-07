using BeninConnect.Modules.Identity.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Identity.Application.Abstractions;
using BeninConnect.Modules.Identity.Application.Commands;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Identity.Application.Blocks;

public sealed class BlockUserHandler(IIdentityDb db, ICurrentUser me, TimeProvider clock) : IRequestHandler<BlockUserCommand, bool>
{
    public async Task<bool> Handle(BlockUserCommand request, CancellationToken ct)
    {
        if (!await db.Users.AnyAsync(u => u.Id == request.UserId, ct))
        {
            throw new NotFoundException("Membre");
        }

        if (!await db.Blocks.AnyAsync(b => b.BlockerId == me.Id && b.BlockedId == request.UserId, ct))
        {
            db.Blocks.Add(UserBlock.Create(me.Id, request.UserId, clock.GetUtcNow()));
            await db.SaveChangesAsync(ct);
        }

        return true;
    }
}
