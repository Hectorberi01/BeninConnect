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

public sealed class CreateAdminHandler(IAdministrationDb db, AdminSession admin, IPasswordHasher hasher, TimeProvider clock) : IRequestHandler<CreateAdminCommand, AdminAccountDto>
{
    public async Task<AdminAccountDto> Handle(CreateAdminCommand request, CancellationToken ct)
    {
        var email = AdminUser.NormalizeEmail(request.Email);
        if (await db.AdminUsers.AnyAsync(a => a.Email == email, ct))
        {
            throw new ConflictException("Un compte administrateur existe déjà avec cette adresse email.");
        }

        var account = AdminUser.Create(Guid.NewGuid(), email, request.DisplayName, hasher.Hash(request.Password), request.Role, clock.GetUtcNow());
        db.AdminUsers.Add(account);
        await db.SaveChangesAsync(ct);
        await admin.LogAsync("Compte admin créé", "Admin", account.Id, $"{account.DisplayName} ({account.Role})", ct);
        return AdminAccountSupport.ToDto(account);
    }
}
