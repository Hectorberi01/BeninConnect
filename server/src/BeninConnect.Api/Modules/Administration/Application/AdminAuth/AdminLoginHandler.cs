using BeninConnect.Modules.Administration.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Administration.Application.AdminSessions;
using BeninConnect.Modules.Administration.Application.Commands;
using BeninConnect.Modules.Administration.Application.Dtos;
using BeninConnect.Modules.Administration.Domain.AdminUsers;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Administration.Application.AdminAuth;

public sealed class AdminLoginHandler(IAdministrationDb db, IPasswordHasher hasher, IAdminTokenService tokens, TimeProvider clock) : IRequestHandler<AdminLoginCommand, AdminAuthResponse>
{
    public async Task<AdminAuthResponse> Handle(AdminLoginCommand request, CancellationToken ct)
    {
        var email = AdminUser.NormalizeEmail(request.Email);
        var account = await db.AdminUsers.FirstOrDefaultAsync(a => a.Email == email, ct);
        if (account is null || !hasher.Verify(account.PasswordHash, request.Password))
        {
            throw new DomainException("Email ou mot de passe incorrect.");
        }

        if (!account.IsActive)
        {
            throw new ForbiddenException("Ce compte administrateur est désactivé.");
        }

        account.RecordLogin(clock.GetUtcNow());
        db.AuditEntries.Add(AuditEntry.Create(account, "Connexion", "Admin", account.Id, "Connexion à la console", clock.GetUtcNow()));
        await db.SaveChangesAsync(ct);
        return new AdminAuthResponse(tokens.CreateToken(account), account.ToMe());
    }
}
