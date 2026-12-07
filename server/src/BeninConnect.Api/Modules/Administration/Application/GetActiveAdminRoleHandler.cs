using BeninConnect.Modules.Administration.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Administration.Application.AdminSessions;
using BeninConnect.Modules.Administration.Application.Queries;
using BeninConnect.Modules.Administration.Domain.AdminUsers;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Administration.Application;

public sealed class GetActiveAdminRoleHandler(IAdministrationDb db) : IRequestHandler<GetActiveAdminRoleQuery, AdminRole?>
{
    public async Task<AdminRole?> Handle(GetActiveAdminRoleQuery request, CancellationToken ct) =>
        await db.AdminUsers.AsNoTracking().Where(a => a.Id == request.AdminId && a.IsActive).Select(a => (AdminRole?)a.Role).FirstOrDefaultAsync(ct);
}
