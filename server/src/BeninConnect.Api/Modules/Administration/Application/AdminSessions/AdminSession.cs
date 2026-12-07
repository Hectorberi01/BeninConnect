using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Administration.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Administration.Contracts.Dtos;
using BeninConnect.Modules.Administration.Domain.AdminUsers;

namespace BeninConnect.Modules.Administration.Application.AdminSessions;

/// <summary>Implémente IAdminSession pour tous les modules : administrateur courant + journal d'audit.</summary>
public sealed class AdminSession(IAdministrationDb db, ICurrentAdmin current, TimeProvider clock) : IAdminSession
{
    private AdminUser? _admin;

    public async Task<AdminUser> GetAccountAsync(CancellationToken ct) =>
        _admin ??= await db.AdminUsers.FirstOrDefaultAsync(a => a.Id == current.Id && a.IsActive, ct)
                   ?? throw new UnauthorizedAccessException("Session administrateur expirée.");

    public async Task<AdminInfo> GetAsync(CancellationToken ct)
    {
        var a = await GetAccountAsync(ct);
        return new AdminInfo(a.Id, a.DisplayName, a.Role.ToString());
    }

    public async Task RequireAsync(Permission permission, CancellationToken ct)
    {
        if (!RolePermissions.Has((await GetAccountAsync(ct)).Role, permission))
        {
            throw new ForbiddenException("Votre rôle ne permet pas cette action.");
        }
    }

    public async Task LogAsync(string action, string targetType, Guid? targetId, string details, CancellationToken ct)
    {
        db.AuditEntries.Add(AuditEntry.Create(await GetAccountAsync(ct), action, targetType, targetId, details, clock.GetUtcNow()));
        await db.SaveChangesAsync(ct);
    }
}
