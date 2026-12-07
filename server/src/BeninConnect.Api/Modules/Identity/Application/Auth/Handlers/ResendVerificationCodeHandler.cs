using BeninConnect.Modules.Identity.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Identity.Application.Abstractions;
using BeninConnect.Modules.Identity.Application.Commands;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Identity.Application.Auth.Handlers;

public sealed class ResendVerificationCodeHandler(IIdentityDb db, AuthSettings settings, IEmailSender email) : IRequestHandler<ResendVerificationCodeCommand, bool>
{
    public async Task<bool> Handle(ResendVerificationCodeCommand request, CancellationToken ct)
    {
        var normalized = User.NormalizeEmail(request.Email ?? string.Empty);
        var user = await db.Users.FirstOrDefaultAsync(u => u.Email == normalized, ct);
        if (user is { IsEmailVerified: false })
        {
            var code = AuthEmails.NewCode(settings);
            user.RenewVerificationCode(code);
            await db.SaveChangesAsync(ct);
            await AuthEmails.SendVerificationAsync(email, user, code, ct);
        }

        return true;
    }
}
