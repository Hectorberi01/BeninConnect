using System.Security.Claims;
using BeninConnect.Modules.Administration.Application;
using BeninConnect.Modules.Administration.Domain;
using BeninConnect.Shared.Infrastructure;
using Microsoft.Extensions.Configuration;
using Microsoft.IdentityModel.JsonWebTokens;
using BeninConnect.Modules.Administration.Application.AdminSessions;
using BeninConnect.Modules.Administration.Domain.AdminUsers;

namespace BeninConnect.Modules.Administration.Infrastructure.AdminInfrastructure;

public sealed class AdminTokenService(JwtOptions options, TimeProvider clock) : IAdminTokenService
{
    public const string RoleClaim = "role";

    public string CreateToken(AdminUser admin) => options.CreateToken(options.AdminAudience, clock.GetUtcNow().UtcDateTime,
        TimeSpan.FromHours(options.AdminLifetimeHours),
    [
        new Claim(JwtRegisteredClaimNames.Sub, admin.Id.ToString()),
        new Claim(JwtRegisteredClaimNames.Email, admin.Email),
        new Claim(JwtRegisteredClaimNames.Name, admin.DisplayName),
        new Claim(RoleClaim, admin.Role.ToString())
    ]);
}
