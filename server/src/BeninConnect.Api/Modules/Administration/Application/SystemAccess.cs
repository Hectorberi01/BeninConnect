using BeninConnect.Modules.Administration.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Administration.Application;

/// <summary>État de la base PostgreSQL (page Système de la console).</summary>
public interface IDatabaseStatus
{
    string DatabaseName { get; }

    Task<bool> CanConnectAsync(CancellationToken ct);
}

/// <summary>Rôle d'un administrateur actif (null : inconnu ou désactivé), vérifié à chaque requête de la console.</summary>
public sealed record GetActiveAdminRoleQuery(Guid AdminId) : IQuery<AdminRole?>;

public sealed class GetActiveAdminRoleHandler(IAdministrationDb db) : IRequestHandler<GetActiveAdminRoleQuery, AdminRole?>
{
    public async Task<AdminRole?> Handle(GetActiveAdminRoleQuery request, CancellationToken ct) =>
        await db.AdminUsers.AsNoTracking().Where(a => a.Id == request.AdminId && a.IsActive).Select(a => (AdminRole?)a.Role).FirstOrDefaultAsync(ct);
}
