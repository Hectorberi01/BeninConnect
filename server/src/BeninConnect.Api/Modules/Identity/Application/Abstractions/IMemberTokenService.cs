using BeninConnect.Modules.Identity.Domain;

namespace BeninConnect.Modules.Identity.Application;

public interface IMemberTokenService
{
    string CreateToken(User user);
}
