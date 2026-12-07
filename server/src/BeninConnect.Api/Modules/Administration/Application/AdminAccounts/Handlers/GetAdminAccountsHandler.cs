using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Administration.Application.AdminSessions;
using BeninConnect.Modules.Administration.Application.Dtos;
using BeninConnect.Modules.Administration.Application.Queries;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Administration.Application.AdminAccounts.Handlers;

public sealed class GetAdminAccountsHandler(IAdministrationDb db) : IRequestHandler<GetAdminAccountsQuery, IReadOnlyList<AdminAccountDto>>
{
    public async Task<IReadOnlyList<AdminAccountDto>> Handle(GetAdminAccountsQuery request, CancellationToken ct) =>
        (await db.AdminUsers.AsNoTracking().OrderBy(a => a.Role).ThenBy(a => a.DisplayName).ToListAsync(ct)).Select(AdminAccountSupport.ToDto).ToList();
}
