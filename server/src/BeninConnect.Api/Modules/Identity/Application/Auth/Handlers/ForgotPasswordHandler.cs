using BeninConnect.Modules.Identity.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Identity.Application.Abstractions;
using BeninConnect.Modules.Identity.Application.Commands;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Identity.Application.Auth.Handlers;

public sealed class ForgotPasswordHandler(IIdentityDb db, AuthSettings settings, IEmailSender email, TimeProvider clock) : IRequestHandler<ForgotPasswordCommand, bool>
{
    public async Task<bool> Handle(ForgotPasswordCommand request, CancellationToken ct)
    {
        var normalized = User.NormalizeEmail(request.Email);
        var user = await db.Users.FirstOrDefaultAsync(u => u.Email == normalized, ct);
        if (user is { IsSuspended: false, IsOfficial: false })
        {
            var code = AuthEmails.NewCode(settings);
            user.RequestPasswordReset(code, clock.GetUtcNow().AddMinutes(settings.PasswordResetMinutes));
            await db.SaveChangesAsync(ct);
            await AuthEmails.SendResetAsync(email, user, code, settings.PasswordResetMinutes, ct);
        }

        return true;
    }
}
