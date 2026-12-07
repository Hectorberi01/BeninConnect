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

namespace BeninConnect.Modules.Administration.Application.AdminAccounts.Handlers;

public sealed class UpdateAdminHandler(IAdministrationDb db, AdminSession admin) : IRequestHandler<UpdateAdminCommand, AdminAccountDto>
{
    public async Task<AdminAccountDto> Handle(UpdateAdminCommand request, CancellationToken ct)
    {
        var me = await admin.GetAccountAsync(ct);
        var account = await db.AdminUsers.FirstOrDefaultAsync(a => a.Id == request.Id, ct) ?? throw new NotFoundException("Compte administrateur");
        var before = $"{account.Role}, {(account.IsActive ? "actif" : "désactivé")}";
        var losesSuperAdmin = account.LosesActiveSuperAdmin(request.Role, request.IsActive);
        account.Update(me.Id, request.DisplayName, request.Role, request.IsActive);

        // Règle sur l'ensemble des comptes : la base compte encore celui-ci tel qu'il était
        if (losesSuperAdmin && await db.AdminUsers.CountAsync(a => a.Role == AdminRole.SuperAdmin && a.IsActive, ct) <= 1)
        {
            throw new DomainException("Il doit rester au moins un SuperAdmin actif.");
        }

        await db.SaveChangesAsync(ct);
        await admin.LogAsync("Compte admin modifié", "Admin", account.Id,
            $"{account.DisplayName} : {before} → {account.Role}, {(account.IsActive ? "actif" : "désactivé")}", ct);
        return AdminAccountSupport.ToDto(account);
    }
}
