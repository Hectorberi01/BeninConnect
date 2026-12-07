using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Administration.Application.AdminSessions;
using BeninConnect.Modules.Administration.Application.Commands;
using BeninConnect.Modules.Administration.Application.Dtos;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Administration.Application.AdminAccounts.Handlers;

public sealed class ResetAdminPasswordHandler(IAdministrationDb db, AdminSession admin, IPasswordHasher hasher) : IRequestHandler<ResetAdminPasswordCommand, AdminAccountDto>
{
    public async Task<AdminAccountDto> Handle(ResetAdminPasswordCommand request, CancellationToken ct)
    {
        var account = await db.AdminUsers.FirstOrDefaultAsync(a => a.Id == request.Id, ct) ?? throw new NotFoundException("Compte administrateur");
        account.ChangePassword(hasher.Hash(request.Password));
        await db.SaveChangesAsync(ct);
        await admin.LogAsync("Mot de passe admin réinitialisé", "Admin", account.Id, account.DisplayName, ct);
        return AdminAccountSupport.ToDto(account);
    }
}
