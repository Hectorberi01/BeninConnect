using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Administration.Application;

public sealed class GetAdminAccountsHandler(IAdministrationDb db) : IRequestHandler<GetAdminAccountsQuery, IReadOnlyList<AdminAccountDto>>
{
    public async Task<IReadOnlyList<AdminAccountDto>> Handle(GetAdminAccountsQuery request, CancellationToken ct) =>
        (await db.AdminUsers.AsNoTracking().OrderBy(a => a.Role).ThenBy(a => a.DisplayName).ToListAsync(ct)).Select(AdminAccountSupport.ToDto).ToList();
}
