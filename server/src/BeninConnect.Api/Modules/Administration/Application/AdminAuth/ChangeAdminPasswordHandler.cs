using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using BeninConnect.Modules.Administration.Application.AdminSessions;
using BeninConnect.Modules.Administration.Application.Commands;
using BeninConnect.Modules.Administration.Application.Dtos;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Administration.Application.AdminAuth;

public sealed class ChangeAdminPasswordHandler(IAdministrationDb db, IPasswordHasher hasher, AdminSession admin) : IRequestHandler<ChangeAdminPasswordCommand, AdminMeDto>
{
    public async Task<AdminMeDto> Handle(ChangeAdminPasswordCommand request, CancellationToken ct)
    {
        var account = await admin.GetAccountAsync(ct);
        if (!hasher.Verify(account.PasswordHash, request.CurrentPassword))
        {
            throw new DomainException("Mot de passe actuel incorrect.");
        }

        account.ChangePassword(hasher.Hash(request.NewPassword));
        await db.SaveChangesAsync(ct);
        await admin.LogAsync("Mot de passe modifié", "Admin", account.Id, "Changement de son mot de passe", ct);
        return account.ToMe();
    }
}
