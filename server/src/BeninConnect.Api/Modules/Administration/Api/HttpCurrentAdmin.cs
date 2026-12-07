using System.Security.Claims;
using BeninConnect.Modules.Administration.Application;
using BeninConnect.Modules.Administration.Contracts;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Mvc;
using Microsoft.IdentityModel.Tokens;
using BeninConnect.Modules.Administration.Application.AdminSessions;

namespace BeninConnect.Modules.Administration.Api;

public sealed class HttpCurrentAdmin(IHttpContextAccessor accessor) : ICurrentAdmin
{
    public Guid Id =>
        Guid.TryParse(accessor.HttpContext?.User.FindFirstValue("sub"), out var id) && accessor.HttpContext!.User.Identity?.AuthenticationType == AdminPolicies.Scheme
            ? id
            : throw new UnauthorizedAccessException("Authentification administrateur requise.");
}
