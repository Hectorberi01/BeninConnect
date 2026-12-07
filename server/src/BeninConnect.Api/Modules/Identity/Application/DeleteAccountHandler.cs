using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Identity.Application.Abstractions;
using BeninConnect.Modules.Identity.Application.Commands;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Identity.Application;

public sealed class DeleteAccountHandler(IIdentityDb db, IPasswordHasher hasher, ICurrentUser me, AccountRemoval accountRemoval)
    : IRequestHandler<DeleteAccountCommand, bool>
{
    public async Task<bool> Handle(DeleteAccountCommand request, CancellationToken ct)
    {
        var user = await db.Users.FirstOrDefaultAsync(u => u.Id == me.Id, ct) ?? throw new NotFoundException("Membre");
        if (!hasher.Verify(user.PasswordHash, request.Password))
        {
            throw new DomainException("Mot de passe incorrect.");
        }

        await accountRemoval.RemoveAsync(user, ct);
        return true;
    }
}
