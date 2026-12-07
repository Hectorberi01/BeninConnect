using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Identity.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Identity.Application;

public sealed class VerifyEmailHandler(IIdentityDb db, IMemberTokenService tokens) : IRequestHandler<VerifyEmailCommand, AuthResponse>
{
    public async Task<AuthResponse> Handle(VerifyEmailCommand request, CancellationToken ct)
    {
        var email = User.NormalizeEmail(request.Email);
        var user = await db.Users.FirstOrDefaultAsync(u => u.Email == email, ct) ?? throw new NotFoundException("Compte");

        user.VerifyEmail(request.Code); // lève EmailVerified → MemberVerified (PublishMemberVerified)
        await db.SaveChangesAsync(ct);

        return new AuthResponse(tokens.CreateToken(user), user.ToDto());
    }
}
