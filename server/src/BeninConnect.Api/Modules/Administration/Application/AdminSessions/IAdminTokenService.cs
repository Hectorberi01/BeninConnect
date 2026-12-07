using BeninConnect.Modules.Administration.Domain;
using BeninConnect.Modules.Administration.Domain.AdminUsers;

namespace BeninConnect.Modules.Administration.Application.AdminSessions;

public interface IAdminTokenService
{
    string CreateToken(AdminUser admin);
}
