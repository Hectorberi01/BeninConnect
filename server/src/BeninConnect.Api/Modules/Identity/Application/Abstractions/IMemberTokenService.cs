using BeninConnect.Modules.Identity.Domain;

namespace BeninConnect.Modules.Identity.Application.Abstractions;

public interface IMemberTokenService
{
    string CreateToken(User user);
}
