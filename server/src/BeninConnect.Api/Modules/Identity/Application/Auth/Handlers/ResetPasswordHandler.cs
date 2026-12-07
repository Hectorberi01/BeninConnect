using BeninConnect.Modules.Identity.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Identity.Application;

public sealed class ResetPasswordHandler(IIdentityDb db, IPasswordHasher hasher, TimeProvider clock) : IRequestHandler<ResetPasswordCommand, bool>
{
    public async Task<bool> Handle(ResetPasswordCommand request, CancellationToken ct)
    {
        var normalized = User.NormalizeEmail(request.Email);
        var user = await db.Users.FirstOrDefaultAsync(u => u.Email == normalized, ct)
                   ?? throw new DomainException("Code expiré : demandez un nouveau code.");
        try
        {
            user.ResetPassword(request.Code, hasher.Hash(request.NewPassword), clock.GetUtcNow());
        }
        finally
        {
            await db.SaveChangesAsync(ct); // garde le compteur d'essais même en cas d'échec
        }

        return true;
    }
}
