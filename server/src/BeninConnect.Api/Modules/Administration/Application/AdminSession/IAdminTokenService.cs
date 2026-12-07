using BeninConnect.Modules.Administration.Domain;

namespace BeninConnect.Modules.Administration.Application;

public interface IAdminTokenService
{
    string CreateToken(AdminUser admin);
}
