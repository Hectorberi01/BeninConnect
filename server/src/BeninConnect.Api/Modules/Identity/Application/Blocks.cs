using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Identity.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Identity.Application;

public sealed record BlockUserCommand(Guid UserId) : ICommand<bool>;

public sealed record UnblockUserCommand(Guid UserId) : ICommand<bool>;

/// <summary>Membres bloqués par le membre connecté, du plus récent au plus ancien.</summary>
public sealed record GetBlockedUsersQuery : IQuery<IReadOnlyList<UserDto>>;

public sealed class BlockUserHandler(IIdentityDb db, ICurrentUser me, TimeProvider clock) : IRequestHandler<BlockUserCommand, bool>
{
    public async Task<bool> Handle(BlockUserCommand request, CancellationToken ct)
    {
        if (request.UserId == me.Id)
        {
            throw new DomainException("Vous ne pouvez pas vous bloquer vous-même.");
        }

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

public sealed class UnblockUserHandler(IIdentityDb db, ICurrentUser me) : IRequestHandler<UnblockUserCommand, bool>
{
    public async Task<bool> Handle(UnblockUserCommand request, CancellationToken ct)
    {
        await db.Blocks.Where(b => b.BlockerId == me.Id && b.BlockedId == request.UserId).ExecuteDeleteAsync(ct);
        return true;
    }
}

public sealed class GetBlockedUsersHandler(IIdentityDb db, ICurrentUser me, UserViews userViews) : IRequestHandler<GetBlockedUsersQuery, IReadOnlyList<UserDto>>
{
    public async Task<IReadOnlyList<UserDto>> Handle(GetBlockedUsersQuery request, CancellationToken ct)
    {
        var blocked = await db.Blocks.AsNoTracking().Where(b => b.BlockerId == me.Id)
            .OrderByDescending(b => b.CreatedAt).Select(b => b.BlockedId).ToListAsync(ct);
        var users = await db.Users.AsNoTracking().Where(u => blocked.Contains(u.Id)).ToDictionaryAsync(u => u.Id, ct);
        var views = (await userViews.ForAsync(me.Id, users.Values.ToList(), ct)).ToDictionary(u => u.Id);
        return blocked.Where(views.ContainsKey).Select(id => views[id]).ToList();
    }
}
